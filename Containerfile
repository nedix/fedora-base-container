ARG FEDORA_VERSION=45

FROM registry.fedoraproject.org/fedora-minimal:${FEDORA_VERSION}

ARG FEDORA_VERSION

RUN sed -E \
        -e "s|(\[main\])|\1\ndeltarpm=1|" \
        -e "s|(\[main\])|\1\nfastestmirror=1|" \
        -e "s|(\[main\])|\1\ninstall_weak_deps=0|" \
        -e "s|(\[main\])|\1\nmax_parallel_downloads=10|" \
        -e "s|(\[main\])|\1\nmetadata_expire=-1|" \
        -i /etc/dnf/dnf.conf \
    && rm /usr/share/dnf5/repos.d/fedora-cisco-openh264.repo \
    || rm /etc/yum.repos.d/fedora-cisco-openh264.repo \
    && dnf makecache --refresh \
    && dnf install -y \
        dnf5-plugins \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm" \
    && mv /etc/yum.repos.d/* /usr/share/dnf5/repos.d/ || true \
    && for FEDORA_VERSION_N in $(seq $(( FEDORA_VERSION - 2 )) "$FEDORA_VERSION"); do \
        sed -E \
            -e "s|\\\$releasever|${FEDORA_VERSION_N}|g" \
            -e "s|^\[fedora|\[fedora-${FEDORA_VERSION_N}|g" \
            /usr/share/dnf5/repos.d/fedora.repo \
            > "/usr/share/dnf5/repos.d/fedora-${FEDORA_VERSION_N}.repo" \
        && dnf config-manager setopt "fedora-${FEDORA_VERSION_N}.enabled=1" \
        && sed -E \
            -e "s|\\\$releasever|${FEDORA_VERSION_N}|g" \
            -e "s|^\[updates|\[fedora-${FEDORA_VERSION_N}-updates|g" \
            /usr/share/dnf5/repos.d/fedora-updates.repo \
            > "/usr/share/dnf5/repos.d/fedora-${FEDORA_VERSION_N}-updates.repo" \
        && dnf config-manager setopt "fedora-${FEDORA_VERSION_N}-updates.enabled=1" \
        && sed -E \
            -e "s|\\\$releasever|${FEDORA_VERSION_N}|g" \
            -e "s|^\[rpmfusion-free|\[fedora-${FEDORA_VERSION_N}-rpmfusion-free|g" \
            /usr/share/dnf5/repos.d/rpmfusion-free.repo \
            > "/usr/share/dnf5/repos.d/fedora-${FEDORA_VERSION_N}-rpmfusion-free.repo" \
        && dnf config-manager setopt "fedora-${FEDORA_VERSION_N}-rpmfusion-free.enabled=1" \
        && sed -E \
            -e "s|\\\$releasever|${FEDORA_VERSION_N}|g" \
            -e "s|^\[rpmfusion-free-updates|\[fedora-${FEDORA_VERSION_N}-rpmfusion-free-updates|g" \
            /usr/share/dnf5/repos.d/rpmfusion-free-updates.repo \
            > "/usr/share/dnf5/repos.d/fedora-${FEDORA_VERSION_N}-rpmfusion-free-updates.repo" \
        && dnf config-manager setopt "fedora-${FEDORA_VERSION_N}-rpmfusion-free-updates.enabled=1" \
        && if [ "$FEDORA_VERSION_N" != "$FEDORA_VERSION" ]; then \
            dnf config-manager setopt "fedora-${FEDORA_VERSION_N}.priority=100" \
            && dnf config-manager setopt "fedora-${FEDORA_VERSION_N}-updates.priority=100" \
            && dnf config-manager setopt "fedora-${FEDORA_VERSION_N}-rpmfusion-free.priority=100" \
            && dnf config-manager setopt "fedora-${FEDORA_VERSION_N}-rpmfusion-free-updates.priority=100" \
        ; fi \
    ; done \
    && rm \
        /usr/share/dnf5/repos.d/fedora.repo \
        /usr/share/dnf5/repos.d/fedora-updates.repo \
        /usr/share/dnf5/repos.d/fedora-updates-testing.repo \
        /usr/share/dnf5/repos.d/rpmfusion-free.repo \
        /usr/share/dnf5/repos.d/rpmfusion-free-updates.repo \
        /usr/share/dnf5/repos.d/rpmfusion-free-updates-testing.repo \
    && dnf clean all

ENTRYPOINT ["/bin/sh"]
