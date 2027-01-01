"""renpy
init -10 python:
"""
# Decides how many marks the stress test shows, from the time each frame takes.

import math


class StressMeter(object):

    def __init__(self, settings):
        self.count = settings["start"]
        self.growth = settings["growth"]
        # Milliseconds left in which the scene may still be loading.
        self.warmup = settings["warmup"]
        self.step = settings["step"]
        self.limit = settings["limit"]
        # A step that fails is repeated, because a hiccup of the computer is not the limit of the engine.
        self.tries = settings["tries"]
        self.failed = 0
        self.score = 0
        self.done = False
        self.elapsed = 0.0
        self.frames = []
        # The number of marks of every finished step, and the frames per second it reached.
        self.counts = []
        self.fps = []

    def add_frame(self, ms):
        if self.done:
            return
        if self.warmup > 0:
            self.warmup -= ms
            return
        self.frames.append(ms)
        self.elapsed += ms
        if self.elapsed < self.step:
            return
        frames = sorted(self.frames)
        slowest_allowed = frames[math.ceil(len(frames) * 0.95) - 1]
        reached = round(len(frames) * 1000 / self.elapsed)
        self.frames = []
        self.elapsed = 0.0
        if slowest_allowed >= self.limit:
            self.failed += 1
            if self.failed < self.tries:
                return
            self.done = True
        self.counts.append(self.count)
        self.fps.append(reached)
        if not self.done:
            self.failed = 0
            self.score = self.count
            self.count = math.ceil(self.count * self.growth)
