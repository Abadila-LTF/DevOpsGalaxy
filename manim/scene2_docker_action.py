# Scene 2 – "Docker in Action - Our Flask App" - Single Frame Transformations
# Author: ChatGPT (for Abadila)
# Manim Community >= 0.18, Python 3.10+
#
# How to render:
#   manim -pql scene2_docker_action.py DockerAction
#   manim -pqh scene2_docker_action.py DockerAction  # high quality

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
# Scene 2: Docker in Action - Single Frame
# ----------------------
class DockerAction(Scene):
    """Docker in action - everything transforms in one frame."""

    def construct(self):
        # Title
        title = Text("Docker in Action", weight=BOLD).scale(1.2).set_color(WHITE)
        self.play(Write(title), run_time=0.8)
        self.wait(0.5)
        
        # Clear and show our Flask app
        self.play(FadeOut(title), run_time=0.3)
        
        # Show our Flask app
        app_title = Text("Our Flask App", weight=BOLD).scale(1.0).set_color(WHITE)
        app_title.move_to(UP * 2.5)
        self.play(Write(app_title), run_time=0.6)
        
        # Flask app code
        


        code_string = '''
        from flask import Flask
        app = Flask(__name__)
        @app.route('/')
        def hello():
            return 'Hello DevOps!'
        '''
        code = Code(code_string=code_string, language='python', background="window")
        code.move_to(ORIGIN)  # Center the code block

        self.play(Write(code), run_time=1.0)
        self.wait(0.8)
        
        # Transform title to Dockerfile
        dockerfile_title = Text("Step 1: Create Dockerfile", weight=BOLD).scale(1.0).set_color(GREEN)
        dockerfile_title.move_to(UP * 2.5)
        self.play(Transform(app_title, dockerfile_title), run_time=0.6)

        dockerfile_string = '''
        FROM python:3.11-slim
        WORKDIR /app
        COPY requirements.txt .
        RUN pip install -r requirements.txt
        COPY app.py .
        EXPOSE 8000
        CMD ["python", "app.py"]
        '''
        dockerfile = Code(code_string=dockerfile_string, language='dockerfile', background="window")
        dockerfile.move_to(ORIGIN)
        
        # Transform to Dockerfile
        self.play(
            Transform(code, dockerfile),
            run_time=1.0
        )
        self.wait(1)
        
        # Transform title to Build
        build_title = Text("Step 2: Build Docker Image", weight=BOLD).scale(1.0).set_color(ORANGE)
        build_title.move_to(UP * 2.5)
        self.play(Transform(app_title, build_title), run_time=0.6)
        
        # Transform to build command
        build_command_string = '''
        docker build -t devops-galaxy:local .
        '''
        build_command = Code(code_string=build_command_string, language='bash', background="window")
        build_command.move_to(ORIGIN)
        self.play(
            Transform(code, build_command),
            run_time=1.0
        )
        self.wait(0.8)
        
        # Show image creation
        image_box = RoundedRectangle(width=3, height=2, corner_radius=0.2, color=BLUE)
        image_box.set_fill(BLUE, opacity=0.1)
        image_box.set_stroke(BLUE, 3)
        image_text = Text("Docker Image", color=WHITE).scale(0.7)
        image = VGroup(image_box, image_text)
        image.move_to(DOWN * 2.5)  # Move further down to avoid overlap
        
        self.play(FadeIn(image), run_time=0.6)
        self.wait(0.8)
        
        # Transform title to Run
        run_title = Text("Step 3: Run Container", weight=BOLD).scale(1.0).set_color(BLUE)
        run_title.move_to(UP * 2.5)
        self.play(Transform(app_title, run_title), run_time=0.6)
        
        # Transform to run command
        run_command_string = '''
        docker run -p 8000:8000 devops-galaxy:local
        '''
        run_command = Code(code_string=run_command_string, language='bash', background="window")
        run_command.move_to(ORIGIN)
        
        self.play(
            Transform(code, run_command),
            run_time=1.0
        )
        
        # Transform image to running container (same size and position)
        container = RoundedRectangle(width=3, height=2, corner_radius=0.2, color=GREEN)
        container.set_fill(GREEN, opacity=0.1)
        container.set_stroke(GREEN, 3)
        container.move_to(DOWN * 2.5)  # Same position as image
        
        # App running inside
        app_running = RoundedRectangle(width=1.5, height=0.8, corner_radius=0.1, color=BLUE)
        app_running.set_fill(BLUE, opacity=0.2)
        app_text = Text("Flask App", color=WHITE).scale(0.5)
        app_running_group = VGroup(app_running, app_text)
        
        # Port mapping
        port_text = Text("Port 8000", color=WHITE).scale(0.4)
        port_text.move_to(DOWN * 0.6)
        
        container_content = VGroup(app_running_group, port_text)
        container_content.move_to(container.get_center())
        
        self.play(
            Transform(image, container),
            Transform(image_text, container_content),
            run_time=1.0
        )
        self.wait(0.8)
        
        # Transform title to Registry
        registry_title = Text("Step 4: Push to Registry", weight=BOLD).scale(1.0).set_color(ORANGE)
        registry_title.move_to(UP * 2.5)
        self.play(Transform(app_title, registry_title), run_time=0.6)
        
        # Transform to registry commands
        registry_commands_string = '''
        docker tag devops-galaxy:local registry.gitlab.com/project/devops-galaxy:v1
        docker push registry.gitlab.com/project/devops-galaxy:v1
        '''
        registry_commands = Code(code_string=registry_commands_string, language='bash', background="window")
        registry_commands.move_to(ORIGIN)
        # scale the registry_commands to the size 2/3 of its original size
        registry_commands.scale(2/3)
        
        self.play(
            Transform(code, registry_commands),
            run_time=1.0
        )
        
        # Transform container to registry (same position)
        registry_box = RoundedRectangle(width=3, height=2, corner_radius=0.2, color=ORANGE)
        registry_box.set_fill(ORANGE, opacity=0.1)
        registry_box.set_stroke(ORANGE, 3)
        registry_box.move_to(DOWN * 2.5)  # Same position as container
        
        registry_text = Text("GitLab Registry", color=WHITE).scale(0.4)
        # not to center , i want GitLab Registry to be in the top of the registry_box
        registry_text.move_to(registry_box.get_center() + UP * 0.8)
        
        self.play(
            Transform(container, registry_box),
            Transform(container_content, registry_text),
            run_time=1.0
        )
        self.wait(1)
        
        # Transform title to Result
        result_title = Text("Result: Portable Application", weight=BOLD).scale(1.0).set_color(GREEN)
        result_title.move_to(UP * 2.5)
        self.play(Transform(app_title, result_title), run_time=0.6)
        
        # Transform to benefits as text
        benefits_lines = [
            "• Runs anywhere with Docker",
            "• Consistent environment",
            "• Easy deployment",
            "• Version controlled"
        ]
        benefits = VGroup(*[
            Text(line, color=WHITE).scale(0.6).next_to(ORIGIN, DOWN, buff=0.5 * i)
            for i, line in enumerate(benefits_lines)
        ])
        # Center the group vertically
        benefits.arrange(DOWN, center=True, aligned_edge=LEFT)
        benefits.move_to(ORIGIN)
        
        self.play(
            FadeOut(code),
            FadeIn(benefits),
            run_time=1.0
        )
        
        # Transform registry to final result
        final_box = RoundedRectangle(width=3, height=2, corner_radius=0.2, color=GREEN)
        final_box.set_fill(GREEN, opacity=0.1)
        final_box.set_stroke(GREEN, 3)
        final_text = Text("Ready for Production!", color=WHITE).scale(0.4)
        final = VGroup(final_box, final_text)
        final.move_to(DOWN * 2.5)  # Keep it in the same position as the image/container
        
        # not to center , i want Ready for Production! to be in the top of the final_box
        final_text.move_to(final_box.get_center() + UP * 0.8)
        
        self.play(
            Transform(container, final_box),
            Transform(container_content, final_text),
            run_time=1.0
        )
        self.wait(1.5)

# End of file