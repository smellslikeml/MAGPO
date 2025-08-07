# syntax=docker/dockerfile:1.4

# Use ARGs for versions to make them easily configurable
ARG CUDA_VERSION=12.2.2
ARG UBUNTU_VERSION=22.04
FROM nvidia/cuda:${CUDA_VERSION}-devel-ubuntu${UBUNTU_VERSION}

ENV CUDA_HOME=/usr/local/cuda-12.2

# Install system dependencies for building Python packages
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    build-essential \
    pkg-config \
    libhdf5-dev \
    && rm -rf /var/lib/apt/lists/*

# Install uv, a fast Python package installer, pinning the version for reproducibility
ARG UV_VERSION=0.1.39
COPY --from=ghcr.io/astral-sh/uv:${UV_VERSION} /uv /usr/local/bin/uv
ENV UV_SYSTEM_PYTHON=1

WORKDIR /app

# Copy dependency manifests first to leverage Docker's layer cache.
# This layer is only rebuilt when pyproject.toml changes.
COPY pyproject.toml ./

# Install Python dependencies using uv
RUN uv sync --extra cuda12

# Copy the rest of the application source code.
# This allows for faster rebuilds when only code changes, not dependencies.
COPY . .

# Set the default command to run the training script
CMD ["python", "mava/systems/gpo/anakin/rec_magpo.py"]
