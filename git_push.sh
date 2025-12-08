#!/bin/bash

# ===============================
# CONFIG
# ===============================
REPO_NAME="flask-k8d-app"
GITHUB_USER="danivaknin011-max"
TOKEN_FILE=".env"        # בקובץ .env חייב להיות: GITHUB_TOKEN=xxxx
BRANCH_NAME="main"
DOCKER_IMAGE="trash-collector:latest"

# ===============================
# Load GitHub Token
# ===============================
if [ ! -f $TOKEN_FILE ]; then
    echo "$TOKEN_FILE not found! Exiting..."
    exit 1
fi

export GITHUB_TOKEN=$(grep GITHUB_TOKEN $TOKEN_FILE | cut -d '=' -f2)
if [ -z "$GITHUB_TOKEN" ]; then
    echo "Token not found in $TOKEN_FILE. Exiting..."
    exit 1
fi

# ===============================
# Create GitHub repo
# ===============================
echo "Creating GitHub repository $REPO_NAME..."
curl -s -H "Authorization: token $GITHUB_TOKEN" \
     -d "{\"name\":\"$REPO_NAME\"}" \
     https://api.github.com/user/repos

# ===============================
# Initialize git repo locally
# ===============================
echo "Initializing local git repo..."
git init
git checkout -b $BRANCH_NAME

# ===============================
# Create README if not exists
# ===============================
if [ ! -f README.md ]; then
    echo "# $REPO_NAME" > README.md
fi

# ===============================
# Add all files and commit
# ===============================
git add .
git commit -m "Initial commit: Auto-created by script"

# ===============================
# Set remote origin
# ===============================
git remote remove origin 2>/dev/null
git remote add origin https://$GITHUB_TOKEN@github.com/$GITHUB_USER/$REPO_NAME.git

# ===============================
# Push to GitHub
# ===============================
echo "Pushing to GitHub..."
git push -u origin $BRANCH_NAME --force

# ===============================
# Build Docker image
# ===============================
echo "Building Docker image..."
docker build -t $DOCKER_IMAGE .

# ===============================
# Run Docker container
# ===============================
echo "Running Docker container..."
docker run -d -p 5001:5001 $DOCKER_IMAGE

# ===============================
# Apply Kubernetes deployment
# ===============================
if [ -d k8s ]; then
    echo "Applying Kubernetes manifests..."
    kubectl apply -f k8s/
else
    echo "No k8s directory found. Skipping kubectl apply."
fi

echo "All done!"
