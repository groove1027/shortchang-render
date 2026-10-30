# 숏창 vast 굽기 서버 이미지 — 10-31 사장님 «미리 깐 이미지»: 서버마다 apt·uv·pip(약 2~3GB)를 새로 깔던 1~2분을 없앤다.
# 꾸러미 판은 vast_render.py 의 옛 SETUP 과 같다(일꾼과 같은 파이썬 3.14 · onnxruntime-gpu 1.31 = CUDA 13·cuDNN 9).
FROM nvidia/cuda:13.0.1-base-ubuntu24.04
ENV DEBIAN_FRONTEND=noninteractive PATH=/root/.local/bin:$PATH NVIDIA_DRIVER_CAPABILITIES=compute,utility,video
RUN apt-get update -qq && apt-get install -y -qq ffmpeg curl ca-certificates && rm -rf /var/lib/apt/lists/*
# 층을 나눈다(10-31 실측: 1.96GB 한 층 gzip 풀기로 서버 뜨기 5~6.5분) — 받기는 층마다 동시, 압축은 zstd(build.yml)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh && uv venv -q -p 3.14 /root/venv
RUN uv pip install -q -p /root/venv/bin/python --no-cache "onnxruntime-gpu[cuda,cudnn]"
RUN uv pip install -q -p /root/venv/bin/python --no-cache torch --index-url https://download.pytorch.org/whl/cpu
RUN uv pip install -q -p /root/venv/bin/python --no-cache numpy soundfile pillow kiwipiepy stanza==1.10.1
# subrule.py 가 쓰는 Stanza 한국어 모델(REUSE_RESOURCES 라 있으면 안 받는다)
RUN /root/venv/bin/python -c "import stanza;stanza.download('ko',processors='tokenize,pos,lemma,depparse',verbose=False)"
