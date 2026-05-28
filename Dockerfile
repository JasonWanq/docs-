FROM ubuntu:jammy

ARG USER_ID
ARG GROUP_ID
ENV DEBIAN_FRONTEND noninteractive

# Direct connection — use default Ubuntu mirrors
COPY gcc-arm-none-eabi_10.3-2021.07-4_amd64.deb /tmp/
RUN dpkg -i /tmp/gcc-arm-none-eabi_10.3-2021.07-4_amd64.deb || true && \
    apt-get update && apt-get install -f -y && rm /tmp/*.deb
RUN apt-get install -y git cmake make ruby gcc python3 python3-pip binutils-arm-none-eabi ninja-build

RUN if [ "$GDB" = "yes" ]; then apt-get install -y gdb; fi

RUN pip install pyyaml

# if either of these are already set the same as the user's machine, leave them be and ignore the error
RUN addgroup --gid $GROUP_ID inav; exit 0;
RUN adduser --disabled-password --gecos '' --uid $USER_ID --gid $GROUP_ID inav; exit 0;

USER inav

RUN git config --global --add safe.directory /src

VOLUME /src

WORKDIR /src

ENTRYPOINT ["/src/cmake/docker.sh"]
