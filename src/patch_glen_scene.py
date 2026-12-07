import argparse
import copy
import hashlib
import json
from pathlib import Path

ACTIVE = "mq055_02_heywood_judy_active"
READY = "livingrelationships_glen_ready"
REQUEST = "livingrelationships_glen_request"
COMFORTABLE = "livingrelationships_glen_comfortable"
DANCE = "livingrelationships_glen_dance"
# Installed build 26161058. Each signature guards the choice socket layout.
HUBS = {
    397: ("Option_01",), 1853: ("vibe_pool",),
    2173: ("life", "where", "return"), 2193: ("base", "porn", "why", "return"),
    2219: ("mox", "join", "return"), 4247: ("hug_window",),
    5158: ("braindance", "mox", "romance_personal", "nc_left"),
    5433: ("kiss_judy",), 7710: ("kiss",),
}


def named(type_name, **fields):
    return {"$type": type_name, **fields}


def cname(value):
    return named("CName", **{"$storage": "string", "$value": value})


def destination(node_id, ordinal=0):
    return named("scnInputSocketId",
                 isockStamp=named("scnInputSocketStamp", name=0, ordinal=ordinal),
                 nodeId=named("scnNodeId", id=node_id))


def socket(ordinal, destinations):
    return named("scnOutputSocket",
                 stamp=named("scnOutputSocketStamp", name=0, ordinal=ordinal),
                 destinations=destinations)


def patch(document, english, dance_workspot):
    scene = document["Data"]["RootChunk"]
    graph = scene["sceneGraph"]["Data"]["graph"]
    nodes = {handle["Data"]["nodeId"]["id"]: handle["Data"] for handle in graph}
    next_node = max(nodes) + 1

    def walk(value):
        if isinstance(value, dict):
            yield value
            for child in value.values():
                yield from walk(child)
        elif isinstance(value, list):
            for child in value:
                yield from walk(child)

    next_handle = max(int(entry["HandleId"]) for entry in walk(document) if "HandleId" in entry) + 1

    def handle(data):
        nonlocal next_handle
        result = {"HandleId": str(next_handle), "Data": data}
        next_handle += 1
        return result

    def append_node(node):
        nonlocal next_node
        result = next_node
        next_node += 1
        node["nodeId"]["id"] = result
        if "questNode" in node:
            node["questNode"]["Data"]["id"] = result
        remap = {item["HandleId"]: handle(None)["HandleId"] for item in walk(node)
                 if "HandleId" in item}
        for item in walk(node):
            if "HandleId" in item:
                item["HandleId"] = remap[item["HandleId"]]
            if item.get("HandleRefId") in remap:
                item["HandleRefId"] = remap[item["HandleRefId"]]
        graph.append(handle(node))
        return result

    def set_request(value, onward, name=REQUEST):
        node = copy.deepcopy(nodes[15219])
        node["outputSockets"] = [socket(0, onward)]
        node["questNode"]["Data"]["type"]["Data"].update(factName=name, value=value)
        return append_node(node)

    def fact(name, value, comparison="Equal"):
        return handle(named("questFactsDBCondition", type=handle(named(
            "questVarComparison_ConditionType", comparisonType=comparison,
            factName=name, value=value))))

    def condition(predicate, yes, no):
        node = copy.deepcopy(nodes[13333])
        node["questNode"]["Data"]["condition"] = predicate
        node["outputSockets"] = [socket(0, yes), socket(1, no)]
        return append_node(node)


    # Reuse the verified dance transition without the entrance that teleports Judy.
    vanilla_judy = nodes[13323]
    entrance, transition = [e["Data"] for e in vanilla_judy["events"]
                            if e["Data"]["$type"] == "scnPlaySkAnimEvent"]
    assert entrance["rootMotionData"]["placementMode"] == "TeleportToStart"
    assert transition["rootMotionData"]["placementMode"] == "Blend"
    assert any(e["Data"].get("rootMotionData", {}).get("placementMode") == "Blend"
               for e in nodes[13341]["events"])
    used_event_ids = {int(item["id"]) for item in walk(scene)
                      if item.get("$type") == "scnSceneEventId"}

    def renew_events(section):
        for event in section["events"]:
            scene_id = event["Data"]["id"]
            new_id = int(scene_id["id"]) + (1 << 50)
            assert new_id not in used_event_ids
            used_event_ids.add(new_id)
            scene_id["id"] = str(new_id)

    # The vanilla loop switches an existing stage workspot. The custom walk
    # released that workspot, so explicitly start a fresh loop at Judy's position.
    dance_loop = copy.deepcopy(nodes[13329])
    loop_params = dance_loop["questNode"]["Data"]["paramsV1"]["Data"]
    assert loop_params["changeWorkspot"] == 1 and loop_params["workspotInstanceId"]["id"] == 13329
    instance_id = loop_params["workspotInstanceId"]["id"]
    original_instance = next(i for i in scene["workspotInstances"]
                             if i["workspotInstanceId"]["id"] == instance_id)
    original_data = next(w["Data"] for w in scene["workspots"]
                         if w["Data"]["dataId"] == original_instance["dataId"])
    assert original_data["workspotResource"]["DepotPath"]["$value"].endswith(
        "mq055__generic__hangouts_dance__01.workspot")
    loop_sequence, = [entry for entry in walk(dance_workspot["Data"]["RootChunk"])
                      if entry.get("$type") == "workSequence" and entry["id"]["id"] == loop_params["entryId"]["id"]]
    assert loop_sequence["idleAnim"]["$value"] == "stand__dance__02"
    assert loop_sequence["loopInfinitely"] == 0
    loop_sequence["loopInfinitely"] = 1

    loop_data = copy.deepcopy(original_data)
    loop_data["dataId"]["id"] = max(w["Data"]["dataId"]["id"] for w in scene["workspots"]) + 1
    assert loop_data["dataId"]["id"] < 4294967295
    loop_data["workspotResource"]["DepotPath"]["$value"] = (
        r"base\livingrelationships\judy_dance_loop.workspot")
    scene["workspots"].append(handle(loop_data))
    loop_instance = copy.deepcopy(original_instance)
    loop_instance["workspotInstanceId"]["id"] = (
        max(i["workspotInstanceId"]["id"] for i in scene["workspotInstances"]) + 1)
    loop_instance["dataId"] = copy.deepcopy(loop_data["dataId"])
    scene["workspotInstances"].append(loop_instance)
    loop_params.update(changeWorkspot=0, teleport=0, playAtActorLocation=1,
                       maxAnimTimeLimit=0,
                       workspotInstanceId=copy.deepcopy(loop_instance["workspotInstanceId"]))
    loop_id = append_node(dance_loop)

    dance_judy = copy.deepcopy(vanilla_judy)
    dance_judy["events"] = [event for event in dance_judy["events"]
                           if event["Data"]["id"] == transition["id"]]
    assert len(dance_judy["events"]) == 1
    entry_animation = dance_judy["events"][0]["Data"]
    entry_animation.update(startTime=0, scalingData=None, poseBlendOutWorkspot=None)
    dance_judy["sectionDuration"]["stu"] = transition["duration"]
    assert dance_judy["outputSockets"][0] == socket(0, [destination(13347)])
    dance_judy["outputSockets"] = [socket(0, [destination(loop_id, 1), destination(13347)])]
    renew_events(dance_judy)
    new_judy = append_node(dance_judy)

    # The normal post-dance return also contains a snap before sitting.
    # Only the new route replaces that snap with root-motion blending.
    seat = copy.deepcopy(nodes[1177])
    seat_starts = [e["Data"]["rootMotionData"] for e in seat["events"]
                   if e["Data"].get("rootMotionData", {}).get("placementMode") == "TeleportToStart"]
    assert len(seat_starts) == 1
    seat_starts[0]["placementMode"] = "Blend"
    renew_events(seat)
    seat_end = seat["outputSockets"][0]["destinations"]
    assert [target["nodeId"]["id"] for target in seat_end] == [1651]
    seat["outputSockets"][0]["destinations"] = [destination(set_request(4, seat_end), 1)]
    new_seat = append_node(seat)
    return_walk = copy.deepcopy(nodes[13461])
    assert return_walk["questNode"]["Data"]["nodeParams"]["Data"]["splineNodeRef"]["$value"] == "#mq055_04_spl_judy_arcade_to_sofa"
    return_targets = return_walk["outputSockets"][0]["destinations"]
    assert [target["nodeId"]["id"] for target in return_targets] == [1177, 13526]
    return_targets[0] = destination(new_seat)
    new_walk = append_node(return_walk)
    dispatch_return = condition(fact(DANCE, 2, "GreaterOrEqual"), [destination(new_walk, 1)], [destination(13461, 1)])
    targets = [target for s in nodes[13359]["outputSockets"] for target in s["destinations"]
               if target["nodeId"]["id"] == 13461]
    assert len(targets) == 1 and targets[0]["isockStamp"]["ordinal"] == 1
    targets[0]["nodeId"]["id"] = dispatch_return

    # Return to the vanilla Judy conversation entry when the custom action ends.
    assert nodes[769]["outputSockets"][0]["destinations"] == [destination(10394, 1)]
    assert nodes[10394]["outputSockets"][0]["destinations"] == [destination(5158)]
    resume_dialogue = condition(fact(ACTIVE, 1), [destination(769, 1)], [])
    seat_resume = seat["outputSockets"][0]["destinations"][0]["nodeId"]["id"]
    graph_node = next(h["Data"] for h in graph if h["Data"]["nodeId"]["id"] == seat_resume)
    graph_node["outputSockets"][0]["destinations"].append(destination(resume_dialogue, 1))

    # Let the mod-owned timer and Stop dancing choice share one guarded
    # exit, using the same animation and music targets as the vanilla XOR.
    vanilla_exit = nodes[14920]["outputSockets"][0]["destinations"]
    assert [target["nodeId"]["id"] for target in vanilla_exit] == [13295, 13915, 15638]
    exit_request = set_request(4, copy.deepcopy(vanilla_exit), DANCE)
    stop_once = condition(fact(DANCE, 2), [destination(exit_request, 1)], [])

    stop_choice = copy.deepcopy(nodes[13293])
    assert stop_choice["options"][0]["caption"]["$value"] == "stop_dancing"
    stop_id = append_node(stop_choice)

    timer = copy.deepcopy(nodes[14917])
    timer_targets = timer["outputSockets"][0]["destinations"]
    assert [target["nodeId"]["id"] for target in timer_targets] == [13293, 14920]
    assert timer_targets[0]["isockStamp"]["name"] == 1
    timer_targets[0]["nodeId"]["id"] = stop_id
    timer_targets[1] = destination(stop_once, 1)
    timer_id = append_node(timer)

    assert timer["isockMappings"][0]["$value"] == "CutDestination"
    stop_choice["outputSockets"][0]["destinations"] = [
        destination(timer_id), destination(stop_once, 1)]
    show_stop = copy.deepcopy(nodes[13401])
    assert show_stop["outputSockets"][0]["destinations"] == [destination(13293)]
    show_stop["outputSockets"] = [socket(0, [destination(stop_id)])]
    show_stop_id = append_node(show_stop)
    dance_judy["outputSockets"][0]["destinations"] = [
        destination(loop_id, 1), destination(13301, 1), destination(show_stop_id, 1)]

    dance_start = nodes[13281]["outputSockets"][0]["destinations"]
    assert [target["nodeId"]["id"] for target in dance_start] == [13333, 13341, 13906, 14925]
    vanilla_choice = nodes[13281]["options"][0]
    vanilla_choice["questCondition"] = handle(named(
        "questLogicalCondition", conditions=[vanilla_choice["questCondition"], fact(DANCE, 0)],
        operation="AND"))
    start_targets = [destination(new_judy), *copy.deepcopy(dance_start[1:3]),
                     destination(timer_id, 1)]
    command = condition(fact(DANCE, 2), start_targets,
                        [destination(set_request(4, [destination(resume_dialogue, 1)]), 1)])
    wait = copy.deepcopy(nodes[14793])
    wait["questNode"]["Data"]["condition"] = fact(DANCE, 1, "NotEqual")
    wait["outputSockets"] = [socket(0, [destination(command, 1)])]
    approach_gate = append_node(wait)
    approach_request = set_request(3, [destination(approach_gate, 1)])
    start_approach = set_request(1, [destination(approach_request, 1)], DANCE)
    choose_dance = condition(fact(DANCE, 0), [destination(start_approach, 1)], [])

    screenplay = scene["screenplayStore"]
    localization = scene["locStore"]
    subtitles = english["Data"]["RootChunk"]["root"]["Data"]["entries"]
    assert any(entry["stringId"] == screenplay["options"][0]["locstringId"]["ruid"]
               for entry in subtitles), "Wrong English localization resource"
    next_item = max(x["itemId"]["id"] for x in screenplay["options"]) + 256
    templates = {(x["localeId"]): x for x in localization["vdEntries"]
                 if x["locstringId"]["ruid"] == screenplay["options"][0]["locstringId"]["ruid"]}
    assert "en_us" in templates and "db_db" in templates

    def label(text):
        nonlocal next_item
        item = copy.deepcopy(screenplay["options"][0])
        item["itemId"]["id"] = next_item
        next_item += 256
        ruid = int.from_bytes(hashlib.sha256(text.encode()).digest()[:8], "big") & ((1 << 62) - 256) | 4
        assert not any(x["locstringId"]["ruid"] == str(ruid) for x in localization["vdEntries"])
        item["locstringId"]["ruid"] = str(ruid)
        screenplay["options"].append(item)
        for offset, (locale, template) in enumerate(templates.items(), 1):
            desc = copy.deepcopy(template)
            variant = str(ruid + offset)
            desc["locstringId"]["ruid"] = str(ruid)
            desc["variantId"]["ruid"] = variant
            desc["vpeIndex"] = len(localization["vpEntries"])
            localization["vdEntries"].append(desc)
            localization["vpEntries"].append(named(
                "scnlocLocStoreEmbeddedVariantPayloadEntry",
                content=text, variantId=named("scnlocVariantId", ruid=variant)))
        assert all(entry["stringId"] != str(ruid) for entry in subtitles)
        subtitles.append(named("localizationPersistenceSubtitleEntry", stringId=str(ruid),
                               femaleVariant=text, maleVariant=text))
        return item["itemId"]

    labels = [label("Let's get more comfortable."), label("Let's get dressed."), label("Dance with me.")]
    subtitles.sort(key=lambda entry: int(entry["stringId"]))
    # These are the Judy conversation pages. Screen and world interaction
    # hubs can coexist with them and can hold V in a seated workspot.
    dance_hubs = {2173, 2193, 2219, 5158}
    for hub_id, expected in HUBS.items():
        hub = nodes[hub_id]
        options = hub["options"]
        assert tuple(o["caption"]["$value"] for o in options) == expected, hub_id
        template = options[0]
        for state, item in enumerate(labels):
            if state == 2 and hub_id not in dance_hubs:
                continue
            option = copy.deepcopy(template)
            option.update(
                caption=cname(("lr_comfortable", "lr_dress", "lr_dance")[state]),
                screenplayOptionId=copy.deepcopy(item), iconTagIds=[], blueline=1,
                isSingleChoice=0, gameplayAction=named("TweakDBID", **{"$storage":"uint64", "$value":"0"}),
                emphasisCondition=None, iconCondition=None, timedCondition=None,
                timedParams=None, bluelineCondition=None, triggerCondition=None,
            )
            if state == 2:
                conditions = [fact(ACTIVE, 1), fact(DANCE, 0),
                              fact("mq055_04_intimate_action_on", 0),
                              fact("mq055_04_player_sits", 0),
                              fact("mq055_pc_trigger_active", 0)]
                option["iconTagIds"] = copy.deepcopy(nodes[13281]["options"][0]["iconTagIds"])
            else:
                conditions = [fact(ACTIVE, 1), fact(READY, 1), fact(COMFORTABLE, state)]
            if len(expected) == 1 and template["questCondition"]:
                conditions.append({"HandleRefId": template["questCondition"]["HandleId"]})
            option["questCondition"] = handle(named(
                "questLogicalCondition", conditions=conditions, operation="AND"))
            assert not any(s["stamp"]["name"] == 0 and s["stamp"]["ordinal"] == len(options)
                           for s in hub["outputSockets"]), hub_id
            action = choose_dance if state == 2 else set_request(state + 1, [destination(hub_id)])
            hub["outputSockets"].insert(len(options), socket(len(options), [destination(action, 1)]))
            options.append(option)

    # Issue a restoration request before Judy's scene deactivation nodes run.
    for from_id, deactivate_id in ((13890, 68), (11927, 11849)):
        candidates = [(s, i, target) for s in nodes[from_id]["outputSockets"]
                      for i, target in enumerate(s["destinations"])
                      if target["nodeId"]["id"] == deactivate_id]
        assert len(candidates) == 1, (from_id, deactivate_id)
        output, index, target = candidates[0]
        output["destinations"][index] = destination(set_request(0, [destination(set_request(2, [target]), 1)], DANCE), 1)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Patch the verified build 26161058 Glen scene export.")
    parser.add_argument("vanilla", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("english", type=Path)
    parser.add_argument("english_output", type=Path)
    parser.add_argument("dance_workspot", type=Path)
    parser.add_argument("dance_workspot_output", type=Path)
    args = parser.parse_args()
    scene_doc = json.loads(args.vanilla.read_bytes())
    english_doc = json.loads(args.english.read_bytes())
    workspot_doc = json.loads(args.dance_workspot.read_bytes())
    patch(scene_doc, english_doc, workspot_doc)
    args.dance_workspot_output.write_text(json.dumps(workspot_doc, ensure_ascii=True), encoding="utf-8")
    args.english_output.write_text(json.dumps(english_doc, ensure_ascii=True), encoding="utf-8")
    args.output.write_text(json.dumps(scene_doc, ensure_ascii=True), encoding="utf-8")
