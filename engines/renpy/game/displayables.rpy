# The two things that Ren'Py's screen language cannot show by itself.

init -4 python:
    import random
    import time

    class WinningLine(renpy.Displayable):
        """The line through the winning cells, which grows from the first to the last."""

        def __init__(self, game):
            super(WinningLine, self).__init__()
            self.game = game
            self.begin = None

        def per_interact(self):
            renpy.redraw(self, 0)

        def render(self, width, height, st, at):
            result = renpy.Render(width, height)
            if not self.game.line:
                self.begin = None
                return result
            if self.begin is None:
                self.begin = st
            part = min((st - self.begin) / seconds("line"), 1.0)
            (x, y), (end_x, end_y) = (cell_place(self.game.line[i]) for i in (0, 2))
            length_x, length_y = (end_x - x) * part, (end_y - y) * part
            thickness = look["board"]["line"]
            length = int(math.hypot(length_x, length_y)) + thickness
            line = Transform(
                box("line", thickness // 2),
                xysize=(length, thickness),
                rotate=math.degrees(math.atan2(end_y - y, end_x - x)),
                rotate_pad=False,
            )
            drawn = renpy.render(line, width, height, st, at)
            drawn_width, drawn_height = drawn.get_size()
            center_x, center_y = x + CELL / 2.0 + length_x / 2, y + CELL / 2.0 + length_y / 2
            result.subpixel_blit(drawn, (center_x - drawn_width / 2, center_y - drawn_height / 2))
            if part < 1.0:
                renpy.redraw(self, 0)
            return result

    class StressMark(object):
        """One mark, with a transform of its own."""

        def __init__(self, index, width, height, settings, rng):
            size = settings["size"]
            self.x, self.y = rng.random() * width, rng.random() * height
            speed, direction = rng.uniform(*settings["speed"]), rng.random() * math.tau
            self.speed_x, self.speed_y = math.cos(direction) * speed, math.sin(direction) * speed
            self.spin = rng.uniform(*settings["spin"])
            self.transform = Transform(MARKS[X if index % 2 == 0 else O], xysize=(size, size), function=self.turn)
            self.angle = 0.0

        def turn(self, transform, st, at):
            transform.rotate = self.angle
            return 0

        def move(self, seconds, width, height):
            self.x += self.speed_x * seconds
            self.y += self.speed_y * seconds
            # Turn toward the inside instead of flipping, so that a mark never sticks to an edge.
            if self.x < 0:
                self.speed_x = abs(self.speed_x)
            elif self.x > width:
                self.speed_x = -abs(self.speed_x)
            if self.y < 0:
                self.speed_y = abs(self.speed_y)
            elif self.y > height:
                self.speed_y = -abs(self.speed_y)
            self.angle += self.spin * seconds

    class StressTest(renpy.Displayable):
        """Adds moving, spinning marks until frames take too long."""

        def __init__(self, settings, benchmark):
            super(StressTest, self).__init__()
            self.settings = settings
            self.benchmark = benchmark
            self.scores = []
            self.start_run()

        def start_run(self):
            self.meter = StressMeter(self.settings)
            self.marks = []
            self.random = random.Random(len(self.scores) + 1)
            self.last_frame = None

        def visit(self):
            return [mark.transform for mark in self.marks]

        def render(self, width, height, st, at):
            now = time.perf_counter()
            passed = now - self.last_frame if self.last_frame is not None else 0.0
            self.last_frame = now
            if passed:
                self.measure(passed * 1000)
            while len(self.marks) < self.meter.count and not self.meter.done:
                self.marks.append(StressMark(len(self.marks), width, height, self.settings, self.random))

            result = renpy.Render(width, height)
            for mark in self.marks:
                mark.move(passed, width, height)
                drawn = renpy.render(mark.transform, width, height, st, at)
                drawn_width, drawn_height = drawn.get_size()
                result.subpixel_blit(drawn, (mark.x - drawn_width / 2, mark.y - drawn_height / 2))
            self.draw_status(result, width, height, st, at)
            renpy.redraw(self, 0)
            return result

        def draw_status(self, result, width, height, st, at):
            meter = self.meter
            if meter.done:
                label = "Score: %d, %d fps at %d" % (meter.score, meter.fps[-1], meter.count)
            else:
                label = "%d marks" % len(self.marks) + (", %d fps" % meter.fps[-1] if meter.fps else "")
            panel = renpy.render(Transform(box("cell"), xysize=(480, 72)), width, height, st, at)
            result.blit(panel, ((width - 480) // 2, 16))
            text = renpy.render(Text(label, size=look["text"]["button"]), width, height, st, at)
            text_width, text_height = text.get_size()
            result.blit(text, (int(width - text_width) // 2, int(16 + (72 - text_height) / 2)))

        def measure(self, ms):
            if self.meter.done:
                return
            self.meter.add_frame(ms)
            if self.meter.done:
                self.scores.append(self.meter.score)
                if self.benchmark:
                    # A displayable may not quit or start over while it is drawing.
                    renpy.timeout(0)

        def event(self, event, x, y, st):
            if self.benchmark and self.meter.done:
                if len(self.scores) < self.settings["runs"]:
                    self.start_run()
                else:
                    save_result("stress", scores=self.scores, counts=self.meter.counts, fps=self.meter.fps)
                    renpy.quit()
            elif self.benchmark:
                renpy.timeout(0.25)
