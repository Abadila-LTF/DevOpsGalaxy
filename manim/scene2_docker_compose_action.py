from __future__ import annotations
from manim import *

BLUE = "#2563eb"
GREEN = "#10b981"
ORANGE = "#f59e0b"
GRAY = "#6b7280"
RED = "#ef4444"
BG = hex_to_rgb("#0a0f1f")

config.frame_rate = 30
config.pixel_height = 1080
config.pixel_width = 1920
config.background_color = rgb_to_color(BG)

class DockerComposeAction(Scene):
    """Scene 2: Docker Compose in Action - showing how docker-compose.yml orchestrates multiple containers."""

    def construct(self):
        # Title
        title = Text("Docker Compose in Action", weight=BOLD).scale(1.2).set_color(WHITE)
        self.play(Write(title), run_time=0.8)
        self.wait(0.5)

        # Clear and show our multi-container setup
        self.play(FadeOut(title), run_time=0.3)

        # Show docker-compose.yml file
        compose_title = Text("docker-compose.yml", weight=BOLD).scale(1.0).set_color(BLUE)
        compose_title.move_to(UP * 2.5)
        self.play(Write(compose_title), run_time=0.6)

        # Create docker-compose.yml content (simplified)
        compose_code = """version: '3.8'
services:
  web:
    build: .
    ports: ["5000:5000"]
    depends_on: [db, redis]
    
  db:
    image: postgres:15
    environment:
      POSTGRES_DB: myapp
      
  redis:
    image: redis:7-alpine"""

        compose_file = Code(code_string=compose_code, language='yaml', background="window")
        compose_file.move_to(ORIGIN)
        compose_file.scale(0.8)
        # move the compose_file to the bottom of the screen
        compose_file.move_to(DOWN * 1)

        self.play(Write(compose_file), run_time=1.2)
        self.wait(1.0)

        # Clear compose file and show the orchestrated containers
        self.play(FadeOut(compose_file), run_time=0.4)

        orchestration_title = Text("One Command: docker compose up", weight=BOLD).scale(1.0).set_color(GREEN)
        orchestration_title.move_to(UP * 2.5)
        self.play(Transform(compose_title, orchestration_title), run_time=0.6)

        # Create container representations in a proper circle
        web_container = RoundedRectangle(width=2.0, height=1.4, corner_radius=0.2, color=BLUE)
        web_container.set_fill(BLUE, opacity=0.1)
        web_container.set_stroke(BLUE, 3)
        web_text = Text("Flask App", color=WHITE).scale(0.5)
        web_container_group = VGroup(web_container, web_text)
        web_container_group.move_to(UP * 1)  # Top of circle

        db_container = RoundedRectangle(width=2.0, height=1.4, corner_radius=0.2, color=GREEN)
        db_container.set_fill(GREEN, opacity=0.1)
        db_container.set_stroke(GREEN, 3)
        db_text = Text("PostgreSQL", color=WHITE).scale(0.5)

        db_container_group = VGroup(db_container, db_text)
        db_container_group.move_to(LEFT * 1.5 + DOWN * 1.3)  # Bottom left of circle

        redis_container = RoundedRectangle(width=2.0, height=1.4, corner_radius=0.2, color=RED)
        redis_container.set_fill(RED, opacity=0.1)
        redis_container.set_stroke(RED, 3)
        redis_text = Text("Redis Cache", color=WHITE).scale(0.5)
        redis_container_group = VGroup(redis_container, redis_text)
        redis_container_group.move_to(RIGHT * 1.5 + DOWN * 1.3)  # Bottom right of circle

        # Show containers appearing
        self.play(
            FadeIn(web_container_group),
            FadeIn(db_container_group),
            FadeIn(redis_container_group),
            run_time=1.0
        )
        self.wait(0.8)

        # Show networking connections in a proper circle
        web_to_db = Line(
            web_container_group.get_bottom() + DOWN * 0.1 + LEFT * 0.3,
            db_container_group.get_top() + UP * 0.1 + RIGHT * 0.3,
            color=WHITE, stroke_width=2
        )
        db_to_redis = Line(
            db_container_group.get_right() + RIGHT * 0.1,
            redis_container_group.get_left() + LEFT * 0.1,
            color=WHITE, stroke_width=2
        )
        redis_to_web = Line(
            redis_container_group.get_top() + UP * 0.1 + LEFT * 0.3,
            web_container_group.get_bottom() + DOWN * 0.1 + RIGHT * 0.3,
            color=WHITE, stroke_width=2
        )

        self.play(
            Create(web_to_db),
            Create(db_to_redis),
            Create(redis_to_web),
            run_time=0.8
        )
        self.wait(0.8)

        # Show the magic - all containers start together
        magic_text = Text("All containers start together!", color=ORANGE).scale(0.8)
        magic_text.move_to(DOWN * 3.2)
        self.play(Write(magic_text), run_time=0.8)
        self.wait(1.0)



        # Benefits list - one at a time in single line
        benefit1 = Text("✅ Automatic networking between services", color=ORANGE).scale(0.8)
        benefit1.move_to(DOWN * 3.2)
        
        benefit2 = Text("✅ Shared environment variables", color=ORANGE).scale(0.8)
        benefit2.move_to(DOWN * 3.2)
        
        benefit3 = Text("✅ Volume management for data persistence", color=ORANGE).scale(0.8)
        benefit3.move_to(DOWN * 3.2)
        
        benefit4 = Text("✅ Easy scaling and updates", color=ORANGE).scale(0.8)
        benefit4.move_to(DOWN * 3.2)

        # Show benefits one by one
        self.play(Transform(magic_text, benefit1), run_time=0.6)
        self.wait(0.8)
        
        self.play(Transform(magic_text, benefit2), run_time=0.6)
        self.wait(0.8)
        
        self.play(Transform(magic_text, benefit3), run_time=0.6)
        self.wait(0.8)
        
        self.play(Transform(magic_text, benefit4), run_time=0.6)
        self.wait(1.0)

        # Final message
        self.play(
            FadeOut(compose_title),
            FadeOut(web_container_group),
            FadeOut(db_container_group),
            FadeOut(redis_container_group),
            FadeOut(web_to_db),
            FadeOut(db_to_redis),
            FadeOut(redis_to_web),
            FadeOut(magic_text),
            run_time=0.4
        )

        final_message = Text("Ready to Build Your Multi-Container App!", weight=BOLD).scale(1.0).set_color(BLUE)
        self.play(Write(final_message), run_time=0.8)
        self.wait(1.0)
