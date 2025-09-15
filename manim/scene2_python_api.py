# Scene 2 – "Our Python API Project" - Simple and Clean
# Author: ChatGPT (for Abadila)
# Manim Community >= 0.18, Python 3.10+
#
# How to render:
#   manim -pql scene2_python_api.py PythonAPI
#   manim -pqh scene2_python_api.py PythonAPI  # high quality

from __future__ import annotations
from manim import *

# ----------------------
# Global styling
# ----------------------
BLUE = "#2563eb"
GREEN = "#10b981"
ORANGE = "#f59e0b"
GRAY = "#6b7280"
BG = hex_to_rgb("#0a0f1f")

config.frame_rate = 30
config.pixel_height = 1080
config.pixel_width = 1920
config.background_color = rgb_to_color(BG)

# ----------------------
# Scene 2: Our Python API Project
# ----------------------
class PythonAPI(Scene):
    """Our starter project - Python API and what we'll do next."""

    def construct(self):
        # Title
        title = Text("Our Starter Project", weight=BOLD).scale(1.2).set_color(WHITE)
        self.play(Write(title), run_time=0.8)
        self.wait(0.5)
        
        # Clear and show Flask app
        self.play(FadeOut(title), run_time=0.3)
        
        # Flask app box - smaller and better positioned
        app_box = RoundedRectangle(width=4, height=2, corner_radius=0.2, color=GREEN).set_stroke(GREEN, 3)
        app_box.set_fill(GREEN, opacity=0.1)
        app_text = Text("Python Flask API", weight=BOLD).scale(0.6).set_color(WHITE)
        app = VGroup(app_box, app_text)
        app.move_to(UP * 1.5)  # Position higher up

        self.play(FadeIn(app), run_time=0.6)
        self.wait(0.5)

        # Show code in a proper code editor style (no code_bg)
        code_str = '''
        from flask import Flask
        app = Flask(__name__)
        @app.route('/')
        def hello():
            return 'Hello DevOps!'
        '''
        code = Code(code_string=code_str, language='python', background="window")
        code.next_to(app, DOWN, buff=0.5)

        self.play(Write(code), run_time=1.2)
        self.wait(0.8)
        # Clear and show what's next
        self.play(FadeOut(app), FadeOut(code), run_time=0.4)
        
        # What we'll do next - centered and clean
        next_title = Text("What We'll Do Next:", weight=BOLD).scale(1.0).set_color(WHITE)
        next_title.move_to(UP * 2)  # Position at top
        self.play(Write(next_title), run_time=0.6)
        self.wait(0.3)
        
        # Steps - compact and well-spaced
        steps = VGroup(
            VGroup(
                Text("1.", color=GREEN, weight=BOLD).scale(0.7),
                Text("Run locally & test", color=WHITE).scale(0.6)
            ).arrange(RIGHT, buff=0.2),
            VGroup(
                Text("2.", color=BLUE, weight=BOLD).scale(0.7),
                Text("Containerize with Docker", color=WHITE).scale(0.6)
            ).arrange(RIGHT, buff=0.2),
            VGroup(
                Text("3.", color=ORANGE, weight=BOLD).scale(0.7),
                Text("Deploy to cloud", color=WHITE).scale(0.6)
            ).arrange(RIGHT, buff=0.2),
            VGroup(
                Text("4.", color=GREEN, weight=BOLD).scale(0.7),
                Text("Add CI/CD pipeline", color=WHITE).scale(0.6)
            ).arrange(RIGHT, buff=0.2),
            VGroup(
                Text("5.", color=GRAY, weight=BOLD).scale(0.7),
                Text("Monitor & scale", color=WHITE).scale(0.6)
            ).arrange(RIGHT, buff=0.2)
        ).arrange(DOWN, buff=0.4, aligned_edge=LEFT)
        
        # Move the steps further down
        steps.move_to(DOWN * 1.2)  # Move steps lower on the screen
        
        self.play(LaggedStart(*[Write(step) for step in steps], lag_ratio=0.2), run_time=1.5)
        self.wait(1)
        
        # Final message - centered
        self.play(FadeOut(next_title), FadeOut(steps), run_time=0.4)
        
        final = Text("Let's Build Something Great!", weight=BOLD).scale(1.0).set_color(GREEN)
        final.move_to(ORIGIN)  # Center the final message
        self.play(Write(final), run_time=0.8)
        self.wait(1.2)

# End of file
