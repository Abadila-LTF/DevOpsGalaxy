# Stage 0 – "Opening & Our First App" DevOps Intro Animation (Manim)
# Author: ChatGPT (for Abadila)
# Manim Community >= 0.18, Python 3.10+
#
# How to render (examples):
#   manim -pqh devops_stage0.py Stage0
#   manim -pql devops_stage0.py Stage0  # faster preview (low quality)
#   manim -p devops_stage0.py Stage0    # production (1080p by default)
#
# Note on audio/music: render the video first, then mix audio with ffmpeg, e.g.:
#   ffmpeg -i media/videos/devops_stage0/1080p60/Stage0.mp4 -i music_track.mp3 \
#          -filter_complex "[1:a]volume=0.30[a1];[0:a][a1]amix=inputs=2:duration=first:dropout_transition=3[a]" \
#          -map 0:v -map "[a]" -c:v copy -shortest stage-0-animation.mp4
#
# This single Scene sequentially plays all sub-scenes described by you.

from __future__ import annotations
from manim import *
import random

# ----------------------
# Global styling / palette
# ----------------------
BLUE = "#2563eb"
GREEN = "#10b981"
ORANGE = "#f59e0b"
GRAY = "#6b7280"
BG = hex_to_rgb("#0a0f1f")  # deep spacey blue

config.frame_rate = 30
config.pixel_height = 1080
config.pixel_width = 1920
config.background_color = rgb_to_color(BG)

# Helper easing
EIO = rate_functions.ease_in_out_sine

# ----------------------
# Utility builders
# ----------------------

def starfield(n=150, width=14, height=8):
    stars = VGroup()
    for _ in range(n):
        x = random.uniform(-width/2, width/2)
        y = random.uniform(-height/2, height/2)
        r = random.uniform(0.005, 0.02)
        d = Dot(point=[x, y, 0], radius=r, color=WHITE)
        d.set_opacity(random.uniform(0.2, 0.9))
        stars.add(d)
    return stars

class Twinkle(Animation):
    def __init__(self, mobj: Mobject, **kwargs):
        super().__init__(mobj, **kwargs)
    def interpolate_mobject(self, alpha: float) -> None:
        # gentle pulse
        self.mobject.set_opacity(0.4 + 0.6*abs(np.sin(alpha*PI)))


def typewriter(text: Text, lag: float = 0.02):
    # Lagged writing of each submobject (letters)
    return LaggedStart(*[Write(ch, rate_func=linear) for ch in text], lag_ratio=lag)


def speech_bubble(txt: str, color=WHITE):
    bubble = RoundedRectangle(corner_radius=0.2, width=8, height=2.2, color=color)
    tail = Polygon(bubble.get_corner(DOWN+LEFT)+0.4*UP, bubble.get_corner(DOWN+LEFT)+0.7*LEFT+0.2*DOWN, bubble.get_corner(DOWN+LEFT)+0.2*DOWN, fill_opacity=1, color=color)
    tail.set_fill(color)
    bubble.add(tail)
    t = Text(txt, weight=BOLD).scale(0.6).set_color(color)
    group = VGroup(bubble, t)
    t.move_to(bubble.get_center())
    return group


def counter(label: str, target: float, color = GREEN):
    title = Text(label).scale(0.5).set_color(GRAY)
    num = Text("0").scale(1.2).set_color(color)
    g = VGroup(title, num).arrange(DOWN, buff=0.15)
    def update_value(m, alpha):
        m.become(Text(str(int(target * alpha))).scale(1.2).set_color(color))
    anim = UpdateFromAlphaFunc(num, update_value, rate_func=EIO)
    return g, anim


def progress_bar(width=3.8, height=0.25, color=BLUE):
    base = RoundedRectangle(corner_radius=0.1, width=width, height=height, color=GRAY).set_stroke(GRAY, 2)
    fill = RoundedRectangle(corner_radius=0.1, width=0.001, height=height, color=color)
    fill.set_fill(color, opacity=1).set_stroke(color, 0)
    fill.move_to(base.get_left() + RIGHT*0.001)
    grp = VGroup(base, fill)
    def anim_fill(runtime=2.0, rf=EIO):
        return fill.animate(rate_func=rf, run_time=runtime).set(width=width-0.02, 
            stretch=True, 
            about_edge=LEFT).move_to(base)
    return grp, anim_fill


def ring_with_label(radius, label, color):
    c = Circle(radius=radius, color=color).set_stroke(color, 3)
    t = Text(label).scale(0.48).set_color(color)
    t.move_to(UP*radius)
    return VGroup(c, t)


# ----------------------
# Main Scene
# ----------------------
class Stage0(Scene):
    """A single scene that plays all 8 parts in sequence."""

    def construct(self):
        self.scene1_title()
        self.clear()
        self.scene2_problem_intro()
        self.clear()
        self.scene3_devops_def()
        self.clear()
        self.scene4_business_impact()
        self.clear()
        self.scene5_course_path()
        self.clear()
        self.scene6_todays_goal()
        self.clear()
        self.scene7_problem_discovery()
        self.clear()
        self.scene8_transition_stage1()

    # ---------------
    # Scene 1: Title
    # ---------------
    def scene1_title(self):
        stars = starfield(180, width=14, height=8)
        self.add(stars)
        self.play(Twinkle(stars), run_time=2)

        title = Text("Foundations of DevOps", weight=BOLD).scale(1.1).set_color(WHITE)
        subtitle = Text("From a small app → to containers → to cloud-native automation").scale(0.55).set_color(GRAY)
        subtitle.next_to(title, DOWN)

        # Typewriter for title, slide-up for subtitle
        self.play(typewriter(title, 0.03))
        self.play(FadeIn(subtitle, shift=0.4*UP, lag_ratio=0.2, rate_func=EIO))

        # subtle zoom towards a star
        bright_star = Dot(radius=0.06, color=BLUE).move_to(ORIGIN)
        self.add(bright_star)
        self.play(FocusOn(bright_star), run_time=1.2)
        self.wait(0.3)

    # ---------------------------
    # Scene 2: Problem Introduction
    # ---------------------------
    def scene2_problem_intro(self):
        divider = Line(UP*3, DOWN*3).set_color(GRAY)
        left_panel = Rectangle(width=5, height=4).set_stroke(GRAY, 1)
        right_panel = left_panel.copy()
        left_panel.next_to(divider, LEFT, buff=0.1)
        right_panel.next_to(divider, RIGHT, buff=0.1)
        self.play(DrawBorderThenFill(left_panel, run_time=0.6), DrawBorderThenFill(right_panel, run_time=0.6), Create(divider))

        devA = VGroup(Circle(radius=0.4, color=GREEN), Text("A").scale(0.6)).arrange(IN, buff=0).move_to(left_panel.get_center()+UP*1.2)
        devB = VGroup(Circle(radius=0.4, color=ORANGE), Text("B").scale(0.6)).arrange(IN, buff=0).move_to(right_panel.get_center()+UP*1.2)
        self.play(FadeIn(devA, shift=LEFT*0.4), FadeIn(devB, shift=RIGHT*0.4))

        check = VGroup(
            Line(LEFT*0.2+DOWN*0.1, ORIGIN, color=GREEN, stroke_width=6),
            Line(ORIGIN, RIGHT*0.3+UP*0.3, color=GREEN, stroke_width=6)
        ).move_to(left_panel.get_center()+DOWN*0.8)
        cross = VGroup(Line(LEFT*0.3+UP*0.3, RIGHT*0.3+DOWN*0.3), Line(LEFT*0.3+DOWN*0.3, RIGHT*0.3+UP*0.3)).set_stroke(RED, 6).move_to(right_panel.get_center()+DOWN*0.8)

        self.play(Create(check), Create(cross))

        ok_lines = VGroup(*[Line(LEFT*0.8+UP*(0.5-0.2*i), LEFT*0.1+UP*(0.5-0.2*i)).set_color(GREEN) for i in range(3)])
        ok_lines.next_to(check, DOWN, buff=0.2)
        err_lines = VGroup(*[Line(RIGHT*0.1+UP*(0.5-0.2*i), RIGHT*0.8+UP*(0.5-0.2*i)).set_color(RED) for i in range(3)])
        err_lines.next_to(cross, DOWN, buff=0.2)
        self.play(LaggedStart(*[Create(l) for l in ok_lines], lag_ratio=0.1), LaggedStart(*[Create(l) for l in err_lines], lag_ratio=0.1))

        bubble = speech_bubble("It works on my machine!", color=WHITE).move_to(UP*2.2)
        self.play(FadeIn(bubble, scale=0.9))
        self.play(bubble.animate.shift(UP*0.2), rate_func=EIO, run_time=0.6)
        self.play(bubble.animate.shift(DOWN*0.2), rate_func=EIO, run_time=0.6)
        self.wait(0.5)

    # ------------------------
    # Scene 3: DevOps Definition
    # ------------------------
    def scene3_devops_def(self):
        hub = Circle(radius=1.0, color=BLUE).set_stroke(BLUE, 8)
        hub_text = Text("DevOps", weight=BOLD).set_color(WHITE)
        hub_group = VGroup(hub, hub_text)

        self.play(GrowFromCenter(hub), FadeIn(hub_text))
        self.play(hub.animate.set_gloss(0.8), run_time=0.4)

        # Branches
        labels = [("Culture", GREEN), ("Practices", ORANGE), ("Tools", BLUE)]
        endpoints = [UP*2.3, LEFT*3+DOWN*0.3, RIGHT*3+DOWN*0.3]
        branches = VGroup()
        icons = VGroup()
        for (lbl, col), end in zip(labels, endpoints):
            line = Line(hub.get_center(), end, color=col).set_stroke(col, 6)
            tag = Text(lbl).scale(0.6).set_color(col).next_to(end, np.sign(end))
            circ = Circle(radius=0.28, color=col).set_fill(col, 0.2).move_to(end)
            branches.add(line)
            icons.add(VGroup(circ, tag))
        self.play(LaggedStart(*[Create(b) for b in branches], lag_ratio=0.15, rate_func=EIO), run_time=1.6)
        self.play(LaggedStart(*[FadeIn(ic, scale=0.7) for ic in icons], lag_ratio=0.15))

        # Infinity loop around hub
        loop1 = Arc(start_angle=0, angle=PI, radius=2.2, color=GRAY).shift(RIGHT*1.1)
        loop2 = Arc(start_angle=PI, angle=PI, radius=2.2, color=GRAY).shift(LEFT*1.1)
        loop = VGroup(loop1, loop2).set_stroke(GRAY, 4)
        self.play(Create(loop))
        self.play(Rotate(loop, angle=TAU, about_point=ORIGIN, rate_func=linear, run_time=3))
        sparks = VGroup(*[Dot(color=YELLOW, radius=0.04).move_to(hub.get_center() + 0.9*RIGHT).copy() for _ in range(12)])
        self.add(sparks)
        self.play(LaggedStart(*[Flash(hub, flash_radius=0.7, color=YELLOW) for _ in range(2)], lag_ratio=0.4))
        self.wait(0.3)

    # ----------------------
    # Scene 4: Business Impact
    # ----------------------
    def scene4_business_impact(self):
        # Four pillars
        labels = ["Speed", "Quality", "Collaboration", "Innovation"]
        colors = [BLUE, GREEN, ORANGE, GRAY]
        pillars = VGroup()
        counters = []
        counter_anims = []
        for i, (lbl, col) in enumerate(zip(labels, colors)):
            p = Rectangle(width=2.8, height=3.8).set_stroke(col, 3)
            t = Text(lbl).scale(0.6).set_color(col)
            g, anim = counter(label="+%s" % ("%d" % (25 + 10*i)), target=25+10*i, color=col)
            group = VGroup(t, p, g).arrange(DOWN, buff=0.25)
            pillars.add(group)
            counters.append(g)
            counter_anims.append(anim)
        pillars.arrange(RIGHT, buff=0.6)
        pillars.shift(UP*0.6)

        self.play(LaggedStart(*[FadeIn(p, shift=UP*0.6) for p in pillars], lag_ratio=0.1))
        self.play(*counter_anims, run_time=2.0)

        # Company logos (as text placeholders) + progress bars
        logos = VGroup(*[Text(n).scale(0.5) for n in ["Amazon", "Netflix", "Google"]])
        logos.arrange(RIGHT, buff=1.0).next_to(pillars, DOWN, buff=0.5)
        bars = VGroup()
        bar_anims = []
        for lg in logos:
            bar, animf = progress_bar()
            grp = VGroup(lg, bar).arrange(DOWN, buff=0.25)
            bars.add(grp)
            bar_anims.append(animf(runtime=1.6))
        bars.arrange(RIGHT, buff=1.2).next_to(pillars, DOWN, buff=0.6)
        self.play(FadeIn(bars))
        self.play(*bar_anims)
        self.wait(0.2)

    # -----------------------------
    # Scene 5: Course Path Rings
    # -----------------------------
    def scene5_course_path(self):
        center_icon = RoundedRectangle(width=2.2, height=1.2, corner_radius=0.2, color=WHITE).set_fill(WHITE, 0.05)
        center_txt = Text("Flask App").scale(0.5)
        center = VGroup(center_icon, center_txt)
        self.play(FadeIn(center, scale=0.9))

        stages = [
            ("Docker", BLUE),
            ("Compose", GREEN),
            ("Kubernetes", ORANGE),
            ("CI/CD", BLUE),
            ("Observability", GREEN),
            ("Terraform", ORANGE),
        ]
        rings = VGroup()
        flows = VGroup()
        for i, (name, col) in enumerate(stages, start=1):
            rg = ring_with_label(1.2+0.5*i, name, col)
            rings.add(rg)
        self.play(LaggedStart(*[Create(r[0]) for r in rings], lag_ratio=0.15, run_time=2.0, rate_func=EIO))
        self.play(LaggedStart(*[FadeIn(r[1], scale=0.8) for r in rings], lag_ratio=0.08))

        # flowing connections
        curves = VGroup()
        for i in range(len(rings)-1):
            c = CubicBezier(center.get_center()+RIGHT*(1.0+i*0.15), UP*(1.0+i*0.1), DOWN*(1.2+i*0.1), RIGHT*(2.2+i*0.15))
            c.set_color(GRAY)
            curves.add(c)
        self.play(LaggedStart(*[Create(c) for c in curves], lag_ratio=0.1))
        self.play(*[ShowPassingFlash(c.copy().set_stroke(BLUE, 6), time_width=0.6) for c in curves])
        self.play(Rotate(VGroup(center, rings, curves), angle=0.15, rate_func=EIO, run_time=1.2))
        self.wait(0.2)

    # -------------------------
    # Scene 6: Today's Goal
    # -------------------------
    def scene6_todays_goal(self):
        checklist_items = [
            "Create a simple Flask app",
            "Run locally & test",
            "Compare envs & fix issues",
            "Prepare for containers",
        ]
        rows = VGroup()
        for txt in checklist_items:
            box = Square(side_length=0.35).set_stroke(WHITE, 2)
            label = Text(txt).scale(0.5)
            row = VGroup(box, label).arrange(RIGHT, buff=0.3)
            rows.add(row)
        rows.arrange(DOWN, aligned_edge=LEFT, buff=0.3).to_edge(LEFT).shift(UP*1.2+RIGHT*0.4)

        self.play(LaggedStart(*[FadeIn(r, shift=RIGHT*0.3) for r in rows], lag_ratio=0.15))

        # Code editor panel
        editor = RoundedRectangle(width=6.8, height=3.4, corner_radius=0.2, color=GRAY).to_edge(RIGHT).shift(UP*1.0+LEFT*0.4)
        code = Text("from flask import Flask\napp = Flask(__name__)\n\n@app.route('/')\ndef home():\n    return 'Hello DevOps'", t2c={"Flask": BLUE}).scale(0.45)
        code.move_to(editor.get_center())
        self.play(DrawBorderThenFill(editor))
        self.play(Write(code, rate_func=linear, run_time=2.0))

        # Terminal panel
        term = RoundedRectangle(width=6.8, height=2.2, corner_radius=0.2, color=GRAY).to_edge(RIGHT).shift(DOWN*1.6+LEFT*0.4)
        term_text = Text("$ flask run\n * Running on http://127.0.0.1:5000\n 200 OK", font="Monospace").scale(0.45)
        term_text.move_to(term.get_center())
        self.play(DrawBorderThenFill(term))
        self.play(Write(term_text, rate_func=linear, run_time=1.2))

        # Browser with progress & success
        browser = RoundedRectangle(width=7.6, height=4.2, corner_radius=0.15, color=WHITE).set_stroke(WHITE, 2)
        header = Rectangle(width=7.6, height=0.5).set_fill(GRAY, 0.5).set_stroke(GRAY, 0)
        header.next_to(browser.get_top(), DOWN, buff=0)
        bar, fill_anim = progress_bar(width=6.4)
        bar.next_to(header, DOWN, buff=0.3)
        page = Text("Hello DevOps").scale(0.8).set_color(GREEN)
        group = VGroup(browser, header, bar)
        group.move_to(ORIGIN)
        self.play(FadeIn(group))
        self.play(fill_anim())
        self.play(Transform(bar, page))

        # Tick checkboxes
        for row in rows:
            box = row[0]
            check = VGroup(
                Line(box.get_left()+RIGHT*0.05+DOWN*0.02, box.get_center()+DOWN*0.05, color=GREEN, stroke_width=6),
                Line(box.get_center()+DOWN*0.05, box.get_right()+LEFT*0.05+UP*0.12, color=GREEN, stroke_width=6)
            )
            self.play(Create(check), run_time=0.3)

        warn = VGroup(RegularPolygon(3).scale(0.25).set_stroke(ORANGE, 3).set_fill(ORANGE, 0.2), Text("!", weight=BOLD).scale(0.4).set_color(ORANGE))
        warn.arrange(IN, buff=0).next_to(group, DOWN, buff=0.2)
        self.play(FadeIn(warn, shift=UP*0.2))
        self.play(warn.animate.shift(UP*0.05), warn.animate.shift(DOWN*0.05))
        self.wait(0.2)

    # ------------------------------
    # Scene 7: Problem Discovery
    # ------------------------------
    def scene7_problem_discovery(self):
        # grid of monitors
        monitors = VGroup()
        for r in range(2):
            row = VGroup()
            for c in range(4):
                m = RoundedRectangle(width=2.8, height=1.7, corner_radius=0.12, color=WHITE).set_stroke(WHITE, 1)
                base = Rectangle(width=0.7, height=0.1).next_to(m, DOWN, buff=0)
                stand = Rectangle(width=0.15, height=0.25).next_to(base, UP, buff=0)
                g = VGroup(m, stand, base)
                row.add(g)
            row.arrange(RIGHT, buff=0.5)
            monitors.add(row)
        monitors.arrange(DOWN, buff=0.4)
        self.play(FadeIn(monitors, shift=UP*0.4))

        # Version conflicts
        v1 = Text("Python 3.11").set_color(BLUE).move_to(monitors[0][1])
        v2 = Text("Python 3.8").set_color(ORANGE).move_to(monitors[0][2])
        self.play(FadeIn(v1), FadeIn(v2))
        self.play(v1.animate.shift(RIGHT*1.2), v2.animate.shift(LEFT*1.2), run_time=0.8, rate_func=EIO)
        boom = Circle(radius=0.4, color=RED).set_fill(RED, 0.3).move_to((v1.get_center()+v2.get_center())/2)
        self.play(GrowFromCenter(boom), Flash(boom, color=YELLOW))

        # Dependency issues
        warn1 = Text("Missing: libssl").scale(0.5).set_color(RED).move_to(monitors[1][1])
        warn2 = Text("pip resolve failed").scale(0.5).set_color(RED).move_to(monitors[1][2])
        self.play(Write(warn1), Write(warn2))

        # Frustrated dev
        dev = VGroup(Circle(radius=0.5, color=ORANGE), Text(":(").scale(0.8).set_color(ORANGE)).arrange(IN, buff=0)
        dev.to_edge(LEFT)
        self.play(FadeIn(dev, shift=LEFT*0.3))

        # Docker hint
        docker_hint = Text("Docker to the rescue →").set_color(GREEN).to_edge(RIGHT)
        self.play(FadeIn(docker_hint, shift=RIGHT*0.3))
        self.wait(0.4)

    # ---------------------------------
    # Scene 8: Transition to Stage 1
    # ---------------------------------
    def scene8_transition_stage1(self):
        # Simple Docker-like logo (box + wave)
        box = RoundedRectangle(width=3.6, height=2.2, corner_radius=0.15, color=BLUE).set_stroke(BLUE, 6)
        bricks = VGroup(*[Rectangle(width=0.7, height=0.4).set_stroke(BLUE, 3) for _ in range(6)])
        for i, b in enumerate(bricks):
            b.move_to(box.get_center() + UP*0.3 + LEFT*1.0 + RIGHT*(i%3)*0.7 + DOWN*(i//3)*0.5)
        logo = VGroup(box, bricks).set_color(BLUE)
        self.play(ScaleInPlace(logo, 0.01))
        self.play(FadeIn(logo, scale=0.7), Rotate(logo, angle=0.2, rate_func=EIO))

        app_card = RoundedRectangle(width=2.6, height=1.4, corner_radius=0.12, color=WHITE)
        app_txt = Text("App").scale(0.6)
        app = VGroup(app_card, app_txt)
        app.move_to(UP*2.0)
        self.play(FadeIn(app, shift=DOWN*0.4))

        # package into container (logo box)
        self.play(app.animate.move_to(logo.get_center()), run_time=1.0, rate_func=EIO)
        lid = Line(box.get_corner(UP+LEFT), box.get_corner(UP+RIGHT)).set_color(BLUE)
        self.play(Create(lid))
        self.play(lid.animate.shift(UP*0.2), run_time=0.3)
        self.play(lid.animate.shift(DOWN*0.25), run_time=0.3)

        coming = Text("Coming Next: Stage 1 – Docker").set_color(WHITE)
        coming.next_to(logo, DOWN, buff=0.6)
        self.play(Write(coming))
        self.wait(0.2)

# End of file
