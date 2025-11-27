FROM python:3.9.6

# 작업 디렉토리 설정
WORKDIR /workspace

# 시스템 패키지 업데이트 및 필수 도구 설치
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    vim \
    libjpeg-dev \
    zlib1g-dev \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# non-root 사용자 생성
RUN useradd -m -s /bin/bash dluser && \
    echo "dluser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    chown -R dluser:dluser /workspace

# requirements.txt 복사 및 패키지 설치
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip setuptools wheel && \
    pip install --no-cache-dir -r requirements.txt

# Jupyter 설정 파일 생성 (root 및 non-root 사용자 모두)
RUN mkdir -p /root/.jupyter /home/dluser/.jupyter && \
    echo "c.NotebookApp.allow_root = True" > /root/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.allow_root = True" >> /root/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.ip = '0.0.0.0'" >> /root/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.port = 32001" >> /root/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.open_browser = False" >> /root/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.notebook_dir = '/workspace'" >> /root/.jupyter/jupyter_notebook_config.py && \
    echo "c.NotebookApp.allow_root = True" > /home/dluser/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.allow_root = True" >> /home/dluser/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.ip = '0.0.0.0'" >> /home/dluser/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.port = 32001" >> /home/dluser/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.open_browser = False" >> /home/dluser/.jupyter/jupyter_notebook_config.py && \
    echo "c.ServerApp.notebook_dir = '/workspace'" >> /home/dluser/.jupyter/jupyter_notebook_config.py && \
    chown -R dluser:dluser /home/dluser/.jupyter

# 작업 디렉토리로 변경
WORKDIR /workspace

# non-root 사용자로 전환
USER dluser

