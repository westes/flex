# Build image for flex's CI: the tools the workflows used to apt-get on every
# run, GNU gettext 1.0, which Ubuntu 22.04 does not package, libtool 2.6.2,
# which it packages only as 2.4.6, and the previous release of flex, which a
# git checkout needs in order to build.
#
# Build it from the top of the source tree, so tools/bootstrap-flex is in the
# build context:
#
#     docker build -f .github/ci-image/Dockerfile -t flex-ci .

# The base image, pinned by digest. To try another Ubuntu release, build with
# --build-arg UBUNTU_IMAGE=ubuntu:24.04 (or similar).
ARG UBUNTU_IMAGE=ubuntu:22.04@sha256:e0f80c829509ef4df9e76bd8944eb7b8ec25cbb379b112a7f9448b2c77a77c9b

FROM ${UBUNTU_IMAGE} AS gettext

ARG GETTEXT_VERSION=1.0
ARG GETTEXT_SHA256=71132a3fb71e68245b8f2ac4e9e97137d3e5c02f415636eb508ae607bc01add7
# Bruno Haible, who signed the release.
ARG GETTEXT_SIGNER_FPR=E0FFBD975397F77A32AB76ECB6301D9E1BBEAC08

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        build-essential ca-certificates curl gpgv xz-utils \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN curl -fsSLO https://ftp.gnu.org/gnu/gettext/gettext-${GETTEXT_VERSION}.tar.xz \
 && curl -fsSLO https://ftp.gnu.org/gnu/gettext/gettext-${GETTEXT_VERSION}.tar.xz.sig \
 && curl -fsSLO https://ftp.gnu.org/gnu/gnu-keyring.gpg

# The hash pins the exact tarball. The signature check needs the signing key's
# own fingerprint on a VALIDSIG line, so a swapped keyring does not help.
RUN echo "${GETTEXT_SHA256}  gettext-${GETTEXT_VERSION}.tar.xz" | sha256sum -c - \
 && gpgv --keyring ./gnu-keyring.gpg --status-fd 1 \
        gettext-${GETTEXT_VERSION}.tar.xz.sig gettext-${GETTEXT_VERSION}.tar.xz \
    | grep -q "^\[GNUPG:\] VALIDSIG ${GETTEXT_SIGNER_FPR} "

# Bundled libraries and no optional extras, so the result needs only the C and
# C++ runtime libraries.
RUN tar -xf gettext-${GETTEXT_VERSION}.tar.xz \
 && mkdir build && cd build \
 && ../gettext-${GETTEXT_VERSION}/configure --prefix=/usr/local \
        --disable-java --disable-curses --disable-acl --disable-openmp \
        --with-included-libxml --with-included-libunistring --without-emacs \
 && make -j"$(nproc)" \
 && make install DESTDIR=/staging

FROM ${UBUNTU_IMAGE} AS libtool

# Ubuntu 22.04 packages libtool 2.4.6, whose configure script does not work on
# macOS 12 and later. Release 2.4.7 and later have the fix, and the configure
# script in a flex tarball is made with whatever libtool the image has, so this
# is the current release. configure.ac asks only for 2.4.7.
ARG LIBTOOL_VERSION=2.6.2
ARG LIBTOOL_SHA256=2ef1067c16c97db930fd740cc9bc3d3ba9a583804ae5ac42cc3e8719e49e191e
# Ileana Dumitrescu, who signed the release. The key in the GNU keyring has
# expired, so gpgv reports it as expired, but still prints VALIDSIG.
ARG LIBTOOL_SIGNER_FPR=FA26CA784BE188927F22B99F6570EA01146F7354

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        build-essential ca-certificates curl gpgv m4 xz-utils \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN curl -fsSLO https://ftp.gnu.org/gnu/libtool/libtool-${LIBTOOL_VERSION}.tar.xz \
 && curl -fsSLO https://ftp.gnu.org/gnu/libtool/libtool-${LIBTOOL_VERSION}.tar.xz.sig \
 && curl -fsSLO https://ftp.gnu.org/gnu/gnu-keyring.gpg

RUN echo "${LIBTOOL_SHA256}  libtool-${LIBTOOL_VERSION}.tar.xz" | sha256sum -c - \
 && gpgv --keyring ./gnu-keyring.gpg --status-fd 1 \
        libtool-${LIBTOOL_VERSION}.tar.xz.sig libtool-${LIBTOOL_VERSION}.tar.xz \
    | grep -q "^\[GNUPG:\] VALIDSIG ${LIBTOOL_SIGNER_FPR} "

RUN tar -xf libtool-${LIBTOOL_VERSION}.tar.xz \
 && mkdir build && cd build \
 && ../libtool-${LIBTOOL_VERSION}/configure --prefix=/usr/local \
 && make -j"$(nproc)" \
 && make install DESTDIR=/staging


FROM ${UBUNTU_IMAGE}

# The same tools the workflows installed, minus gettext and autopoint. The
# hosted runner image preinstalls others that the workflows never listed,
# which a bare container lacks: build-essential, git and certificates are
# added here, and curl and gnupg are for the bootstrap script below.
#
# Recommended packages are left out. They roughly doubled the image, mostly
# the LLVM development files that clang recommends, and every job pulls the
# image. TeX is the one thing that needs naming: make distcheck builds the
# manual's DVI file, which takes tex and the basic fonts but none of the rest
# of the texlive package.
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        build-essential ca-certificates curl git gnupg \
        gcc clang autoconf automake libtool bison help2man lzip texinfo \
        texlive-binaries texlive-base \
 && rm -rf /var/lib/apt/lists/*

COPY --from=gettext /staging/usr/local /usr/local
# The libtool from the libtool stage must come before the apt one, which is
# in /usr/bin: /usr/local/bin is ahead of it in PATH.
COPY --from=libtool /staging/usr/local /usr/local
RUN ldconfig

# A git checkout has no scan.c, and building it needs a flex that is already
# installed. Build a release, which ships a scan.c. The script checks its
# hash and its signature.
COPY tools/bootstrap-flex /tmp/bootstrap-flex
RUN sh /tmp/bootstrap-flex /usr/local && rm /tmp/bootstrap-flex
