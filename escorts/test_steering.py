#!/usr/bin/env python3
"""Kinematic stand-in for escort Flank / Hold / Attack (no Godot required)."""

from __future__ import annotations

import math
import sys


CATCH_SPEED = 78.0
GAIN = 5.6
TURN = 10.0
DT = 1.0 / 60.0


def lerp_vec(a: tuple[float, float, float], b: tuple[float, float, float], t: float):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t)


def add(a, b):
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def scale(a, s):
    return (a[0] * s, a[1] * s, a[2] * s)


def length(a) -> float:
    return math.sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2])


def clamp_speed(v, max_spd):
    mag = length(v)
    if mag > max_spd and mag > 1e-8:
        return scale(v, max_spd / mag)
    return v


def steer(pos, vel, target, player_vel, match_player: bool):
    gain = 5.6 if match_player else 8.5
    turn = 10.0 if match_player else 14.0
    desired = scale(sub(target, pos), gain)
    if match_player:
        desired = add(desired, player_vel)
    desired = clamp_speed(desired, CATCH_SPEED)
    t = 1.0 - math.exp(-turn * DT)
    vel = lerp_vec(vel, desired, t)
    pos = add(pos, scale(vel, DT))
    return pos, vel


def xform_offset(origin, basis_x, basis_y, basis_z, offset):
    return add(origin, add(add(scale(basis_x, offset[0]), scale(basis_y, offset[1])), scale(basis_z, offset[2])))


def simulate(steps, pos, vel, target_fn, player_vel_fn, match_player):
    for i in range(steps):
        pos, vel = steer(pos, vel, target_fn(i), player_vel_fn(i), match_player)
    return pos, vel


def almost(a, b, eps=1.25):
    return abs(a - b) <= eps


def main() -> int:
    # Player faces -Z (Godot fighter). Slot 0 is left / slightly ahead.
    offset = (-6.4, 1.35, -9.2)
    basis_x, basis_y, basis_z = (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0)
    player = (0.0, 0.0, 8.0)
    flank0 = xform_offset(player, basis_x, basis_y, basis_z, offset)
    assert almost(flank0[0], -6.4), flank0
    assert almost(flank0[2], -1.2), flank0  # 8 + (-9.2)

    # FLANK: drone starts off-slot; player flies down -Z; drone catches the moving slot.
    start = add(flank0, (18.0, 0.0, 12.0))
    pvel = (0.0, 0.0, -32.0)

    def flank_target(i):
        p = add(player, scale(pvel, DT * i))
        return xform_offset(p, basis_x, basis_y, basis_z, offset)

    def pvel_fn(_i):
        return pvel

    pos, vel = simulate(180, start, (0.0, 0.0, 0.0), flank_target, pvel_fn, True)
    end_slot = flank_target(180)
    dist = length(sub(pos, end_slot))
    print("flank_err", round(dist, 3), "pos", tuple(round(c, 2) for c in pos))
    if dist > 2.5:
        print("FAIL flank did not catch the wing slot")
        return 1

    # HOLD: freeze world point; player keeps moving; drone stays put.
    hold = pos
    hold_start = pos

    def hold_target(_i):
        return hold

    def zero(_i):
        return (0.0, 0.0, 0.0)

    pos, vel = simulate(120, hold_start, vel, hold_target, zero, False)
    drift = length(sub(pos, hold))
    print("hold_drift", round(drift, 3))
    if drift > 1.0:
        print("FAIL hold drifted", drift)
        return 1

    # ATTACK: chase a junk target ahead; distance must fall.
    junk = add(pos, (0.0, 0.0, -40.0))
    attack_start = pos
    start_d = length(sub(attack_start, junk))

    def attack_target(_i):
        aim_len = max(length(sub(junk, pos)), 0.01)
        # standoff is applied inside the sim via the current pos; use junk as the chase point.
        return junk

    pos, vel = simulate(90, attack_start, (0.0, 0.0, 0.0), attack_target, zero, False)
    end_d = length(sub(pos, junk))
    print("attack_dist", round(start_d, 2), "->", round(end_d, 2))
    if end_d >= start_d - 8.0:
        print("FAIL attack did not close on target")
        return 1

    # Gear charges: collect twice, activate twice → two drones, then stronger-gun threshold.
    charges = 0
    level = 0
    max_e = 4

    def grant():
        nonlocal charges
        if level + charges >= max_e:
            return False
        charges += 1
        return True

    def activate():
        nonlocal charges, level
        if charges <= 0 or level >= max_e:
            return False
        charges -= 1
        level += 1
        return True

    assert grant() and grant()
    assert activate() and level == 1
    assert activate() and level == 2
    gun_scale = 1.35 if level >= 2 else 1.0
    print("escort_level", level, "gun_scale", gun_scale)
    if gun_scale != 1.35:
        print("FAIL second drone should fatten the gun")
        return 1

    print("OK escorts Flank/Hold/Attack + upgrade")
    return 0


if __name__ == "__main__":
    sys.exit(main())
