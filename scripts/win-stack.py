#!/usr/bin/env python3
import json
import subprocess
import sys


def hyprctl(*args):
    return subprocess.run(["hyprctl", *args], capture_output=True, text=True).stdout


def dispatch(lua):
    return hyprctl("dispatch", lua)


def focus(address):
    return dispatch('hl.dsp.focus({ window = "address:%s" })' % address)


def ws_clients(ws):
    clients = json.loads(hyprctl("clients", "-j"))
    return [c for c in clients if c["workspace"]["id"] == ws and not c["floating"]]


def direction(anchor, win):
    dx = anchor["at"][0] - win["at"][0]
    dy = anchor["at"][1] - win["at"][1]
    if abs(dx) > abs(dy):
        return "right" if dx > 0 else "left"
    return "down" if dy > 0 else "up"


def stack_on(ws, active):
    wins = ws_clients(ws)
    anchor = next((c for c in wins if c["address"] == active), None)
    if anchor is None and wins:
        anchor = wins[0]
    if anchor is None:
        return
    if not anchor["grouped"]:
        focus(anchor["address"])
        dispatch("hl.dsp.group.toggle()")
    for addr in [c["address"] for c in wins if c["address"] != anchor["address"]]:
        cur = ws_clients(ws)
        me = next((c for c in cur if c["address"] == addr), None)
        group = next((c for c in cur if c["address"] == anchor["address"]), None)
        if me is None or group is None or me["grouped"]:
            continue
        focus(addr)
        dispatch('hl.dsp.window.move({ into_group = "%s" })' % direction(group, me))
    focus(anchor["address"])


def stack_off(ws, active):
    for c in ws_clients(ws):
        if c["grouped"]:
            focus(c["address"])
            dispatch("hl.dsp.window.move({ out_of_group = true })")
    focus(active)


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "on"
    ws = json.loads(hyprctl("activeworkspace", "-j"))["id"]
    active = json.loads(hyprctl("activewindow", "-j")).get("address", "")
    if mode == "on":
        stack_on(ws, active)
    else:
        stack_off(ws, active)


main()
