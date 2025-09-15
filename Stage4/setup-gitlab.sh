#!/bin/bash

# DevOps Galaxy - Stage 4 GitLab CI/CD Setup Script (Linux/Mac)

echo "🔄 Setting up GitLab CI/CD for DevOps Galaxy..."

# Check if git is available
if ! command -v git &> /dev/null; then
    echo "❌ git is not installed. Please install git first."
    exit 1
fi

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "📦 Initializing git repository..."
    git init
    git add .
    git commit -m "Initial commit"
fi

echo "🔧 GitLab CI/CD Setup Instructions:"
echo "=================================="
echo ""
echo "1. Create a new GitLab project:"
echo "   - Go to https://gitlab.com/projects/new"
echo "   - Choose 'Create blank project'"
echo "   - Name: devops-galaxy"
echo "   - Visibility: Private or Public"
echo ""
echo "2. Add GitLab remote:"
echo "   git remote add origin https://gitlab.com/<username>/devops-galaxy.git"
echo ""
echo "3. Set up CI/CD variables in GitLab:"
echo "   - Go to Settings > CI/CD > Variables"
echo "   - Add KUBE_CONFIG variable:"
echo "     - Key: KUBE_CONFIG"
echo "     - Value: $(kubectl config view --raw --minify | base64 -w 0)"
echo "     - Type: Variable"
echo "     - Environment scope: All"
echo "     - Protected: Yes"
echo "     - Masked: No"
echo ""
echo "4. Copy pipeline configuration:"
echo "   cp full-pipeline/.gitlab-ci.yml ."
echo ""
echo "5. Push to GitLab:"
echo "   git add ."
echo "   git commit -m 'Add CI/CD pipeline'"
echo "   git push -u origin main"
echo ""
echo "6. Monitor pipeline:"
echo "   - Go to CI/CD > Pipelines in GitLab"
echo "   - Watch the pipeline execute automatically"
echo ""
echo "✅ Setup instructions complete!"
echo ""
echo "📚 Next steps:"
echo "  - Create GitLab project and follow instructions above"
echo "  - Test the pipeline with a simple commit"
echo "  - Explore GitLab CI/CD interface"
