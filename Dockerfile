FROM thinca/vim:latest@sha256:51e85b10a34004521569b919dfc367be2347b7e7539598d21fd7289d397b8431

# reviewdog
ENV REVIEWDOG_VERSION=v0.21.3

RUN wget -O - -q "https://raw.githubusercontent.com/reviewdog/reviewdog/${REVIEWDOG_VERSION}/install.sh" \
    | sh -s -- -b /usr/local/bin/ "${REVIEWDOG_VERSION}"
RUN apk --update add git && \
    rm -rf /var/lib/apt/lists/* && \
    rm /var/cache/apk/*

COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
