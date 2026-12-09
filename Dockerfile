# 숏창 vast 굽기 서버 이미지 — 10-31 사장님 «미리 깐 이미지»: 서버마다 apt·uv·pip(약 2~3GB)를 새로 깔던 1~2분을 없앤다.
# 꾸러미 판은 vast_render.py 의 옛 SETUP 과 같다(일꾼과 같은 파이썬 3.14 · onnxruntime-gpu 1.31 = CUDA 13·cuDNN 9).
# 12-10 판 2: 사장님 «숏창을 4K 60프레임으로» — 사이 화면 RIFE(rife-ncnn-vulkan 20221029 + rife-v4.6 · 맥·윈 일꾼과 같은 판)를 /opt/rife 에(source.rife_bin 이 찾는 자리).
#   RIFE 는 Vulkan 으로 돈다: 꾸러미 libvulkan1(로더)·libgomp1(ncnn OpenMP) + NVIDIA Vulkan ICD 이름표(아래 json — 드라이버 라이브러리 libGLX_nvidia.so.0 은
#   컨테이너 도구가 «graphics» 능력일 때 올려 준다 → NVIDIA_DRIVER_CAPABILITIES=all · vast_render.py 도 빌릴 때 같은 값을 준다).
#   이미지 이름표를 :2 로 올림 — 같은 :1 이면 이미 받아 둔 기계(vast_good.json)가 옛 이미지를 그대로 써 RIFE 가 없다.
FROM nvidia/cuda:13.0.1-base-ubuntu24.04
ENV DEBIAN_FRONTEND=noninteractive PATH=/root/.local/bin:$PATH NVIDIA_DRIVER_CAPABILITIES=all
RUN apt-get update -qq && apt-get install -y -qq ffmpeg curl ca-certificates unzip libvulkan1 libgomp1 && rm -rf /var/lib/apt/lists/*
RUN mkdir -p /usr/share/vulkan/icd.d && printf '{"file_format_version":"1.0.0","ICD":{"library_path":"libGLX_nvidia.so.0","api_version":"1.3.0"}}\n' > /usr/share/vulkan/icd.d/nvidia_icd.json
RUN mkdir -p /opt/rife && curl -LsSf -o /tmp/r.zip https://github.com/nihui/rife-ncnn-vulkan/releases/download/20221029/rife-ncnn-vulkan-20221029-ubuntu.zip \
 && unzip -q /tmp/r.zip -d /opt/rife && rm /tmp/r.zip && chmod +x /opt/rife/rife-ncnn-vulkan-20221029-ubuntu/rife-ncnn-vulkan \
 && test -d /opt/rife/rife-ncnn-vulkan-20221029-ubuntu/rife-v4.6
# 층을 나눈다(10-31 실측: 1.96GB 한 층 gzip 풀기로 서버 뜨기 5~6.5분) — 받기는 층마다 동시, 압축은 zstd(build.yml)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh && uv venv -q -p 3.14 /root/venv
RUN uv pip install -q -p /root/venv/bin/python --no-cache "onnxruntime-gpu[cuda,cudnn]"
RUN uv pip install -q -p /root/venv/bin/python --no-cache torch --index-url https://download.pytorch.org/whl/cpu
RUN uv pip install -q -p /root/venv/bin/python --no-cache numpy soundfile pillow kiwipiepy stanza==1.10.1
# subrule.py 가 쓰는 Stanza 한국어 모델(REUSE_RESOURCES 라 있으면 안 받는다)
RUN /root/venv/bin/python -c "import stanza;stanza.download('ko',processors='tokenize,pos,lemma,depparse',verbose=False)"
