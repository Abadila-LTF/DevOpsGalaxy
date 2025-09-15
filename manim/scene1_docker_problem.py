# Scene 1 – "The Docker Problem & Solution" - Simple and Clean
# Author: ChatGPT (for Abadila)
# Manim Community >= 0.18, Python 3.10+
#
# How to render:
#   manim -pql scene1_docker_problem.py DockerProblem
#   manim -pqh scene1_docker_problem.py DockerProblem  # high quality

from __future__ import annotations
from manim import *
import random

# ----------------------
# Global styling
# ----------------------
BLUE = "#2563eb"
GREEN = "#10b981"
ORANGE = "#f59e0b"
RED = "#ef4444"
GRAY = "#6b7280"
BG = hex_to_rgb("#0a0f1f")

config.frame_rate = 30
config.pixel_height = 1080
config.pixel_width = 1920
config.background_color = rgb_to_color(BG)

EIO = rate_functions.ease_in_out_sine

def typewriter(text: Text, lag: float = 0.02):
    return LaggedStart(*[Write(ch, rate_func=linear) for ch in text], lag_ratio=lag)

# ----------------------
# Scene 1: Docker Problem & Solution
# ----------------------
class DockerProblem(Scene):
    """The Docker problem - 'works on my machine' and how Docker solves it."""

    def construct(self):
        # Title
        title = Text("The Docker Problem", weight=BOLD).scale(1.2).set_color(WHITE)
        self.play(Write(title), run_time=0.8)
        self.wait(0.5)
        
        # Clear and show the problem
        self.play(FadeOut(title), run_time=0.3)
        
        # Show the classic quote
        quote = Text("'It works on my machine!'", weight=BOLD).scale(1.0).set_color(RED)
        self.play(Write(quote), run_time=0.8)
        self.wait(0.8)
        
        # Clear and show the problem visualization
        self.play(FadeOut(quote), run_time=0.3)
        
        # Create developer laptop
        dev_laptop = RoundedRectangle(width=3, height=2, corner_radius=0.2, color=GREEN)
        dev_laptop.set_fill(GREEN, opacity=0.15)
        dev_text = Text("Developer", color=WHITE).scale(0.7)
        dev_laptop_group = VGroup(dev_laptop, dev_text)
        dev_laptop_group.move_to(LEFT * 3.5)
        
        # Create production server
        prod_server = RoundedRectangle(width=3, height=2, corner_radius=0.2, color=RED)
        prod_server.set_fill(RED, opacity=0.15)
        prod_text = Text("Production", color=WHITE).scale(0.7)
        prod_server_group = VGroup(prod_server, prod_text)
        prod_server_group.move_to(RIGHT * 3.5)
        
        # Show both machines
        self.play(FadeIn(dev_laptop_group), FadeIn(prod_server_group), run_time=0.8)
        
        # Add explanation text
        explanation = Text("Different environments, different problems", color=GRAY).scale(0.6)
        explanation.move_to(DOWN * 2.5)
        self.play(Write(explanation), run_time=0.6)
        self.wait(0.5)
        
        # Show the app moving from dev to prod
        app_box = RoundedRectangle(width=1.8, height=1, corner_radius=0.1, color=BLUE)
        app_box.set_fill(BLUE, opacity=0.25)
        app_text = Text("Flask App", color=WHITE).scale(0.6)
        app = VGroup(app_box, app_text)
        # Position above the developer box
        app.move_to(dev_laptop_group.get_center() + UP * 2)
        
        self.play(FadeIn(app), run_time=0.4)
        self.wait(0.3)
        
        # Add transfer explanation
        transfer_text = Text("Transferring app to production...", color=GRAY).scale(0.6)
        transfer_text.move_to(DOWN * 2.5)
        self.play(Transform(explanation, transfer_text), run_time=0.4)
        
        # Move app from dev to prod (above production box)
        self.play(app.animate.move_to(prod_server_group.get_center() + UP * 2), run_time=1.0)
        self.wait(0.5)
        
        # Show the problem - app breaks
        self.play(app.animate.set_color(RED), run_time=0.3)
        problem_text = Text("❌ FAILS!", color=RED, weight=BOLD).scale(0.8)
        problem_text.next_to(prod_server_group, DOWN, buff=0.2)
        self.play(Write(problem_text), run_time=0.6)
        self.wait(0.8)
        
        # Clear and show the problems
        self.play(FadeOut(dev_laptop_group), FadeOut(prod_server_group), FadeOut(app), FadeOut(problem_text), FadeOut(explanation), run_time=0.4)
        
        # Show the problems list
        problems_title = Text("The Problems:", weight=BOLD).scale(1.0).set_color(WHITE)
        problems_title.move_to(UP * 2)
        self.play(Write(problems_title), run_time=0.6)
        
        problems = VGroup(
            Text("• Different Python versions", color=RED).scale(0.7),
            Text("• Missing dependencies", color=RED).scale(0.7),
            Text("• Different operating systems", color=RED).scale(0.7),
            Text("• Environment inconsistencies", color=RED).scale(0.7)
        ).arrange(DOWN, buff=0.4, aligned_edge=LEFT)
        problems.move_to(ORIGIN)
        problems.move_to(DOWN * 1.5)
        
        self.play(LaggedStart(*[Write(problem) for problem in problems], lag_ratio=0.2), run_time=1.2)
        self.wait(1)
        
        # Clear and show Docker solution
        self.play(FadeOut(problems_title), FadeOut(problems), run_time=0.4)
        
        # Docker solution title
        solution_title = Text("Docker Solution", weight=BOLD).scale(1.2).set_color(GREEN)
        self.play(Write(solution_title), run_time=0.8)
        self.wait(0.5)
        
        # Clear and show container concept
        self.play(FadeOut(solution_title), run_time=0.3)
        
        # Show container visualization
        container = RoundedRectangle(width=6, height=4, corner_radius=0.2, color=BLUE)
        container.set_fill(BLUE, opacity=0.1)
        container.set_stroke(BLUE, 3)
        
        # Container label
        container_label = Text("Docker Container", color=BLUE, weight=BOLD).scale(0.7)
        container_label.next_to(container, UP, buff=0.3)
        
        # App inside container
        app_in_container = RoundedRectangle(width=2.5, height=1.4, corner_radius=0.1, color=GREEN)
        app_in_container.set_fill(GREEN, opacity=0.25)
        app_text_in_container = Text("Flask App", color=WHITE).scale(0.6)
        app_in_container_group = VGroup(app_in_container, app_text_in_container)
        
        # Python version
        python_text = Text("Python 3.11", color=WHITE).scale(0.5)
        python_text.move_to(UP * 1.0)
        
        # Dependencies
        deps_text = Text("All Dependencies", color=WHITE).scale(0.5)
        deps_text.move_to(DOWN * 1.0)
        
        container_content = VGroup(app_in_container_group, python_text, deps_text)
        container_content.move_to(container.get_center())
        
        self.play(DrawBorderThenFill(container), run_time=0.8)
        self.play(Write(container_label), run_time=0.6)
        self.play(FadeIn(container_content), run_time=0.6)
        
        # Add container explanation
        container_explanation = Text("Everything packaged together - consistent everywhere!", color=GREEN).scale(0.6)
        container_explanation.move_to(DOWN * 2.8)
        self.play(Write(container_explanation), run_time=0.8)
        self.wait(1.2)
        
        # Show the benefits
        self.play(FadeOut(container), FadeOut(container_content), FadeOut(container_label), FadeOut(container_explanation), run_time=0.4)
        
        benefits_title = Text("Docker Benefits:", weight=BOLD).scale(1.0).set_color(WHITE)
        benefits_title.move_to(UP * 2)
        self.play(Write(benefits_title), run_time=0.6)
        
        benefits = VGroup(
            Text("✅ Consistency - 'Runs everywhere'", color=GREEN).scale(0.7),
            Text("✅ Portability - Any machine", color=GREEN).scale(0.7),
            Text("✅ Isolation - No conflicts", color=GREEN).scale(0.7),
            Text("✅ Speed - Fast startup", color=GREEN).scale(0.7)
        ).arrange(DOWN, buff=0.4, aligned_edge=LEFT)
        benefits.move_to(ORIGIN)
        benefits.move_to(DOWN * 1.5)
        
        self.play(LaggedStart(*[Write(benefit) for benefit in benefits], lag_ratio=0.2), run_time=1.2)
        self.wait(1.5)
        
        # Final message
        self.play(FadeOut(benefits_title), FadeOut(benefits), run_time=0.4)
        
        final = Text("Let's Containerize Our App!", weight=BOLD).scale(1.0).set_color(GREEN)
        final.move_to(ORIGIN)
        self.play(Write(final), run_time=0.8)
        self.wait(1.2)

# End of file
