# Use the latest Jenkins LTS base image with JDK 21
FROM jenkins/jenkins:lts-jdk21

# Switch to root to install system packages
USER root

# Update and install essential tools
RUN apt-get update && apt-get install -y \
    lsb-release \
    python3-pip \
    curl \
    gnupg2 \
    ca-certificates \
    git && \
    rm -rf /var/lib/apt/lists/*

# -------------------------------
# Install Docker CLI and Docker Compose
# -------------------------------
RUN install -m 0755 -d /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc && \
    chmod a+r /etc/apt/keyrings/docker.asc && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
    https://download.docker.com/linux/debian $(. /etc/os-release && echo \"$VERSION_CODENAME\") stable" \
    > /etc/apt/sources.list.d/docker.list && \
    apt-get update && apt-get install -y docker-ce-cli && \
    rm -rf /var/lib/apt/lists/*

# Install Docker Compose (v2.x)
RUN curl -SL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" -o /usr/local/bin/docker-compose && \
    chmod +x /usr/local/bin/docker-compose

# -------------------------------
# Install Node.js (LTS version)
# -------------------------------
RUN curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

# Verify installations
RUN docker --version && \
    docker-compose --version && \
    node -v && npm -v && \
    git --version && \
    python3 --version

# Switch back to Jenkins user
USER jenkins

# -------------------------------
# Install Jenkins plugins
# -------------------------------
RUN jenkins-plugin-cli --plugins "blueocean docker-workflow json-path-api"

# Expose Jenkins ports
EXPOSE 8080 50000

# Default startup command
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/jenkins.sh"]
