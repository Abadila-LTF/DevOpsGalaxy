# Scene 1 – "DevOps Introduction" - Simple and Clean
# Author: ChatGPT (for Abadila)
# Manim Community >= 0.18, Python 3.10+
#
# How to render:
#   manim -pql scene1_devops_intro.py DevOpsIntro
#   manim -pqh scene1_devops_intro.py DevOpsIntro  # high quality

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
# Scene 1: DevOps Introduction
# ----------------------
class DevOpsIntro(Scene):
    """Simple DevOps introduction - what it is and why it matters."""

    def construct(self):
        # Title
        title = Text("What is DevOps?", weight=BOLD).scale(1.2).set_color(WHITE)
        self.play(Write(title), run_time=0.8)
        self.wait(0.5)
        
        # Clear and show definition
        self.play(FadeOut(title), run_time=0.3)
        
        # DevOps definition
        devops_text = Text("DevOps = Development + Operations", weight=BOLD).scale(0.8).set_color(BLUE)
        self.play(Write(devops_text), run_time=0.8)
        self.wait(0.5)
        
        # Three pillars
        self.play(FadeOut(devops_text), run_time=0.3)
        
        # Culture
        culture = VGroup(
            Circle(radius=0.8, color=GREEN).set_stroke(GREEN, 4),
            Text("Culture", weight=BOLD).scale(0.6).set_color(GREEN)
        )
        culture.move_to(LEFT * 3)
        
        # Practices
        practices = VGroup(
            Circle(radius=0.8, color=ORANGE).set_stroke(ORANGE, 4),
            Text("Practices", weight=BOLD).scale(0.6).set_color(ORANGE)
        )
        practices.move_to(ORIGIN)
        
        # Tools
        tools = VGroup(
            Circle(radius=0.8, color=BLUE).set_stroke(BLUE, 4),
            Text("Tools", weight=BOLD).scale(0.6).set_color(BLUE)
        )
        tools.move_to(RIGHT * 3)
        
        # Show all three
        self.play(FadeIn(culture), FadeIn(practices), FadeIn(tools), run_time=0.8)
        self.wait(0.6)
        
        # Benefits
        self.play(FadeOut(culture), FadeOut(practices), FadeOut(tools), run_time=0.4)
        
        benefits = VGroup(
            Text("✓ Faster Deployments", color=GREEN).scale(0.7),
            Text("✓ Better Quality", color=GREEN).scale(0.7),
            Text("✓ Team Collaboration", color=GREEN).scale(0.7),
            Text("✓ Continuous Improvement", color=GREEN).scale(0.7)
        ).arrange(DOWN, buff=0.5)
        
        self.play(LaggedStart(*[Write(b) for b in benefits], lag_ratio=0.2), run_time=1.2)
        self.wait(1)
        
        # Clear for next scene
        self.play(FadeOut(benefits), run_time=0.4)

# End of file
