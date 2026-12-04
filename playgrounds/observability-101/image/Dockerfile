# Built on top of the Observable Cafe playground image (the `root` context),
# adding the collection pipeline the course needs from Module 3 on.
FROM root

ARG TARGETARCH
ARG VICTORIAMETRICS_VERSION

USER root
ENV HOME=/root

# jq reads the JSON that vmagent and VictoriaMetrics answer with.
RUN command -v jq > /dev/null || { apt-get update && apt-get install -y --no-install-recommends jq && rm -rf /var/lib/apt/lists/*; }

# The collection pipeline: installed, not enabled. Lessons start what they need.
RUN --mount=type=bind,source=install-victoriametrics.sh,target=/install-victoriametrics.sh /install-victoriametrics.sh

COPY _rootfs/ /

ENV USER=laborant
USER $USER
ENV HOME=/home/$USER

COPY --chown=$USER:$USER welcome $HOME/.welcome
RUN sed -i "s/VERSION/${VICTORIAMETRICS_VERSION#v}/g" $HOME/.welcome
