FROM thinca/vim:latest@sha256:b3ac5e76dea1b36b3d937a506b9120e1c77bec9eb2f2c772d838414732da3889

# reviewdog
ENV REVIEWDOG_VERSION=v0.21.3

RUN wget -O - -q "https://raw.githubusercontent.com/reviewdog/reviewdog/${REVIEWDOG_VERSION}/install.sh" \
    | sh -s -- -b /usr/local/bin/ "${REVIEWDOG_VERSION}"
RUN apk --update add git && \
    rm -rf /var/lib/apt/lists/* && \
    rm /var/cache/apk/*

COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
