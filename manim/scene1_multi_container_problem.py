from __future__ import annotations
from manim import *

BLUE = "#2563eb"
GREEN = "#10b981"
ORANGE = "#f59e0b"
GRAY = "#6b7280"
RED = "#ef4444"
PURPLE = "#8b5cf6"
BG = hex_to_rgb("#0a0f1f")

config.frame_rate = 30
config.pixel_height = 1080
config.pixel_width = 1920
config.background_color = rgb_to_color(BG)

class MultiContainerProblem(Scene):
    """Scene 1: The Multi-Container Problem - showing why single containers aren't enough."""

    def construct(self):
        # Title
        title = Text("The Multi-Container Problem", weight=BOLD).scale(1.2).set_color(WHITE)
        self.play(Write(title), run_time=0.8)
        self.wait(0.5)

        # Clear and show our current setup
        self.play(FadeOut(title), run_time=0.3)

        # Show our current Flask app
        current_title = Text("Our Current Setup", weight=BOLD).scale(1.0).set_color(WHITE)
        current_title.move_to(UP * 2.5)
        self.play(Write(current_title), run_time=0.6)

        # Single Flask container
        flask_container = RoundedRectangle(width=3, height=2, corner_radius=0.2, color=BLUE)
        flask_container.set_fill(BLUE, opacity=0.1)
        flask_container.set_stroke(BLUE, 3)
        flask_container.move_to(ORIGIN)

        flask_text = Text("Flask App", color=WHITE).scale(0.7)
        flask_text.move_to(flask_container.get_center())

        self.play(DrawBorderThenFill(flask_container), run_time=0.6)
        self.play(Write(flask_text), run_time=0.6)
        self.wait(0.8)

        # Add "working" indicator
        working_text = Text("✅ Working!", color=GREEN).scale(0.6)
        working_text.next_to(flask_container, DOWN, buff=0.3)
        self.play(Write(working_text), run_time=0.5)
        self.wait(0.8)

        # Transform title to show the problem
        problem_title = Text("But Apps Need More Than Just Code!", weight=BOLD).scale(1.0).set_color(ORANGE)
        problem_title.move_to(UP * 2.5)
        self.play(Transform(current_title, problem_title), run_time=0.6)

        # Show missing services with question marks
        missing_services = VGroup(
            RoundedRectangle(width=2.5, height=1.5, corner_radius=0.2, color=GRAY).set_fill(GRAY, opacity=0.1).set_stroke(GRAY, 2),
            RoundedRectangle(width=2.5, height=1.5, corner_radius=0.2, color=GRAY).set_fill(GRAY, opacity=0.1).set_stroke(GRAY, 2),
            RoundedRectangle(width=2.5, height=1.5, corner_radius=0.2, color=GRAY).set_fill(GRAY, opacity=0.1).set_stroke(GRAY, 2)
        ).arrange(RIGHT, buff=0.8)
        missing_services.move_to(DOWN * 3)

        # Add question marks and labels
        db_box = missing_services[0]
        db_text = Text("Database?", color=GRAY).scale(0.6)
        db_text.move_to(db_box.get_center())

        cache_box = missing_services[1]
        cache_text = Text("Cache?", color=GRAY).scale(0.6)
        cache_text.move_to(cache_box.get_center())

        broker_box = missing_services[2]
        broker_text = Text("Message\nBroker?", color=GRAY).scale(0.6)
        broker_text.move_to(broker_box.get_center())

        self.play(
            FadeIn(missing_services),
            Write(db_text),
            Write(cache_text),
            Write(broker_text),
            run_time=1.0
        )
        self.wait(0.8)

        # Show the complexity problem
        complexity_title = Text("Managing Multiple Containers is Complex", weight=BOLD).scale(1.0).set_color(RED)
        complexity_title.move_to(UP * 2.5)
        self.play(Transform(current_title, complexity_title), run_time=0.6)

        # Show manual commands - positioned on the left
        commands = VGroup(
            Text("docker run -d --name db postgres:15", color=WHITE).scale(0.4),
            Text("docker run -d --name web --link db myapp:latest", color=WHITE).scale(0.4),
            Text("docker run -d --name cache redis:7", color=WHITE).scale(0.4),
            Text("docker run -d --name broker rabbitmq:3", color=WHITE).scale(0.4)
        ).arrange(DOWN, buff=0.3, aligned_edge=LEFT)
        commands.move_to(LEFT * 3.5)

        # Clear previous content
        self.play(
            FadeOut(flask_container),
            FadeOut(flask_text),
            FadeOut(working_text),
            FadeOut(missing_services),
            FadeOut(db_text),
            FadeOut(cache_text),
            FadeOut(broker_text),
            run_time=0.4
        )

        self.play(LaggedStart(*[Write(cmd) for cmd in commands], lag_ratio=0.2), run_time=1.2)
        self.wait(0.8)

        # Show the problems with manual approach - positioned on the right
        problems = VGroup(
            Text("❌ Hard to remember all commands", color=RED).scale(0.4),
            Text("❌ Difficult to manage dependencies", color=RED).scale(0.4),
            Text("❌ No easy way to share configuration", color=RED).scale(0.4),
            Text("❌ Complex networking setup", color=RED).scale(0.4)
        ).arrange(DOWN, buff=0.3, aligned_edge=LEFT)
        problems.move_to(RIGHT * 3.5)

        self.play(LaggedStart(*[Write(problem) for problem in problems], lag_ratio=0.2), run_time=1.2)
        self.wait(1.0)

        # Clear and show the solution
        self.play(
            FadeOut(current_title),
            FadeOut(commands),
            FadeOut(problems),
            run_time=0.4
        )

        solution_title = Text("Docker Compose Solves This!", weight=BOLD).scale(1.0).set_color(GREEN)
        solution_title.move_to(UP * 2.5)
        self.play(Write(solution_title), run_time=0.6)

        # Show docker-compose.yml file
        compose_code = '''
        version: "3.9"
        services:
          web:
            build: .
            ports:
              - "8000:8000"
            depends_on:
              - db
          db:
            image: postgres:15
        '''
        compose_file = Code(code_string=compose_code, language='yaml', background="window")
        compose_file.move_to(ORIGIN)
        # scale the compose_file down to 2/3 of its original size
        compose_file.scale(2/3)

        self.play(Write(compose_file), run_time=1.0)
        self.wait(0.8)


    
        # Show the benefits - one at a time in a single line
        benefit1 = Text("✅ One command: docker compose up", color=GREEN).scale(0.6)
        benefit1.move_to(DOWN * 3.5)
        
        benefit2 = Text("✅ Automatic dependency management", color=GREEN).scale(0.6)
        benefit2.move_to(DOWN * 3.5)
        
        benefit3 = Text("✅ Shared configuration file", color=GREEN).scale(0.6)
        benefit3.move_to(DOWN * 3.5)
        
        benefit4 = Text("✅ Easy networking between services", color=GREEN).scale(0.6)
        benefit4.move_to(DOWN * 3.5)
        
        # Show first benefit
        self.play(Write(benefit1), run_time=0.6)
        self.wait(0.8)
        
        # Transform to second benefit
        self.play(Transform(benefit1, benefit2), run_time=0.6)
        self.wait(0.8)
        
        # Transform to third benefit
        self.play(Transform(benefit1, benefit3), run_time=0.6)
        self.wait(0.8)
        
        # Transform to fourth benefit
        self.play(Transform(benefit1, benefit4), run_time=0.6)
        self.wait(0.8)
        self.wait(1.0)

        # Clear for next scene
        self.play(
            FadeOut(solution_title),
            FadeOut(compose_file),
            FadeOut(benefit1),
            run_time=0.4
        )

        final_message = Text("Let's See Docker Compose in Action!", weight=BOLD).scale(1.0).set_color(BLUE)
        self.play(Write(final_message), run_time=0.8)
        self.wait(1.0)
