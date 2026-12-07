import argparse
import copy
import hashlib
import json
from pathlib import Path

ACTIVE = "mq055_02_heywood_judy_active"
READY = "livingrelationships_glen_ready"
REQUEST = "livingrelationships_glen_request"
COMFORTABLE = "livingrelationships_glen_comfortable"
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


def patch(document, english):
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

    def set_request(value, onward):
        nonlocal next_node
        result = next_node
        next_node += 1
        node = copy.deepcopy(nodes[15219])
        node["nodeId"]["id"] = result
        node["outputSockets"] = [socket(0, onward)]
        quest = node["questNode"]["Data"]
        quest["id"] = result
        quest["type"]["Data"].update(factName=REQUEST, value=value)
        for item in walk(node):
            if "HandleId" in item:
                item["HandleId"] = handle(None)["HandleId"]
        graph.append(handle(node))
        return result

    def fact(name, value):
        return handle(named("questFactsDBCondition", type=handle(named(
            "questVarComparison_ConditionType", comparisonType="Equal",
            factName=name, value=value))))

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

    labels = [label("Let's get more comfortable."), label("Let's get dressed.")]
    subtitles.sort(key=lambda entry: int(entry["stringId"]))
    for hub_id, expected in HUBS.items():
        hub = nodes[hub_id]
        options = hub["options"]
        assert tuple(o["caption"]["$value"] for o in options) == expected, hub_id
        template = options[0]
        for state, item in enumerate(labels):
            option = copy.deepcopy(template)
            option.update(
                caption=cname("lr_dress" if state else "lr_comfortable"),
                screenplayOptionId=copy.deepcopy(item), iconTagIds=[], blueline=1,
                isSingleChoice=0, gameplayAction=named("TweakDBID", **{"$storage":"uint64", "$value":"0"}),
                emphasisCondition=None, iconCondition=None, timedCondition=None,
                timedParams=None, bluelineCondition=None, triggerCondition=None,
            )
            conditions = [fact(ACTIVE, 1), fact(READY, 1), fact(COMFORTABLE, state)]
            if len(expected) == 1 and template["questCondition"]:
                conditions.append({"HandleRefId": template["questCondition"]["HandleId"]})
            option["questCondition"] = handle(named(
                "questLogicalCondition", conditions=conditions, operation="AND"))
            assert not any(s["stamp"]["name"] == 0 and s["stamp"]["ordinal"] == len(options)
                           for s in hub["outputSockets"]), hub_id
            action = set_request(state + 1, [destination(hub_id)])
            hub["outputSockets"].insert(len(options), socket(len(options), [destination(action, 1)]))
            options.append(option)

    # Issue a restoration request before Judy's scene deactivation nodes run.
    for from_id, deactivate_id in ((13890, 68), (11927, 11849)):
        candidates = [(s, i, target) for s in nodes[from_id]["outputSockets"]
                      for i, target in enumerate(s["destinations"])
                      if target["nodeId"]["id"] == deactivate_id]
        assert len(candidates) == 1, (from_id, deactivate_id)
        output, index, target = candidates[0]
        output["destinations"][index] = destination(set_request(2, [target]), 1)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Patch the verified build 26161058 Glen scene export.")
    parser.add_argument("vanilla", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("english", type=Path)
    parser.add_argument("english_output", type=Path)
    args = parser.parse_args()
    scene_doc = json.loads(args.vanilla.read_bytes())
    english_doc = json.loads(args.english.read_bytes())
    patch(scene_doc, english_doc)
    args.english_output.write_text(json.dumps(english_doc, ensure_ascii=True), encoding="utf-8")
    args.output.write_text(json.dumps(scene_doc, ensure_ascii=True), encoding="utf-8")
