FROM thinca/vim:latest@sha256:0af92232f560a4750cd96e0ad9be8cb67e63823fd8e921ae57201179ac29e297

# reviewdog
ENV REVIEWDOG_VERSION=v0.21.3

RUN wget -O - -q "https://raw.githubusercontent.com/reviewdog/reviewdog/${REVIEWDOG_VERSION}/install.sh" \
    | sh -s -- -b /usr/local/bin/ "${REVIEWDOG_VERSION}"
RUN apk --update add git && \
    rm -rf /var/lib/apt/lists/* && \
    rm /var/cache/apk/*

COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
