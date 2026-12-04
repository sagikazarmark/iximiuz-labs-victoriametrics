FROM root AS base

ARG DEBUG=false

USER root
ENV HOME=/root


ARG VICTORIAMETRICS_VERSION
RUN --mount=type=bind,source=install.sh,target=/install.sh /install.sh

COPY _rootfs/ /


ENV USER=laborant
USER $USER
ENV HOME=/home/$USER


FROM base

RUN /usr/share/victoriametrics/start.sh

COPY --chown=$USER:$USER welcome $HOME/.welcome
RUN sed -i "s/VERSION/$(victoria-metrics --version 2>&1 | head -1 | grep -oP 'v[\d.]+')/g" $HOME/.welcome
