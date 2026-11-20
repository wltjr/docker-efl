#!/bin/bash
# Copyright 2024 William L. Thomson Jr. <w@wltjr.com>
#
# Distributed under the terms of The GNU Public License v3.0 (GPLv3)

CPUC=$(awk '/^processor/{n+=1}END{print n}' /proc/cpuinfo)
PATH="~/.local/bin:${PATH}"

# set default user password
chpasswd <<< "ubuntu:ubuntu"

# download EFL, unpack into src, compile will take place in build
curl -L -o /tmp/efl.txz -L "${EFL_URL}"
mkdir /tmp/efl
cd /tmp/efl
mkdir build src
cd src
tar --strip=1 -xJf /tmp/efl.txz
cd ../
rm -v /tmp/efl.txz

# configure
meson setup \
	--buildtype debug \
	--localstatedir /var/lib \
	--prefix /usr \
	--sysconfdir /etc \
	--wrap-mode nodownload \
	-Dcrypto=openssl \
	-Dopengl=es-egl \
	-Dbindings= \
	-Devas-loaders-disabler=json,xcf,dds,heif,tga,avif,jxl,raw \
	-Decore-imf-loaders-disabler=ibus,scim,xim \
	-Daudio=true \
	-Davahi=false \
	-Dx11=true \
	-Dfb=false \
	-Dsdl=false \
	-Dwl=true \
	-Dbuffer=false \
	-Ddrm=true \
	-Dcocoa=false \
	-Dphysics=true \
	-Deeze=true \
	-Deina-magic-debug=true \
	-Ddebug-threads=false \
	-Dbuild-examples=false \
	-Dbuild-tests=false \
	-Dglib=true \
	-Dg-mainloop=false \
	-Dgstreamer=true \
	-Dpulseaudio=true \
	-Dpipewire=true \
	-Dnetwork-backend=none \
	-Dxpresent=false \
	-Dinput=true \
	-Dxinput2=true \
	-Dxinput22=true \
	-Dtslib=false \
	-Deject-path=detect \
	-Dmount-path=detect \
	-Dunmount-path=detect \
	-Dharfbuzz=true \
	-Dfribidi=false \
	-Dfontconfig=true \
	-Dedje-sound-and-video=true \
	-Dpixman=false \
	-Dhyphen=false \
	-Dembedded-lz4=false \
	-Dlibmount=true \
	-Dvnc-server=false \
	-Dv4l2=true \
	-Dwl-deprecated=false \
	-Ddrm-deprecated=false \
	-Dnls=true \
	-Dmono-beta=false \
	-Dnative-arch-optimization=true \
	-Dsystemd=true \
	-Ddictionaries-hyphen-dir=/usr/share/hyphen/ \
	-Delementary-base-dir=.elementary \
	-Dlua-interpreter=luajit \
	-Dinstall-eo-files=false \
	build \
	src

# Workaround: Replace SO_REUSEPORT with SO_REUSEADDR for CI/docker environments where SO_REUSEPORT is not supported
find . -type f -exec sed -i 's/SO_REUSEPORT/SO_REUSEADDR/g' {} +

# compile, install, and clean up after build
ninja -C build -j${CPUC} && ninja -C build install && rm -r /tmp/efl

# download elogind, unpack into src, compile will take place in build
curl -L -o /tmp/elogind.tgz -L "${ELOGIND_URL}"
mkdir /tmp/elogind
cd /tmp/elogind
mkdir build src
cd src
tar --strip=1 -xzf /tmp/elogind.tgz
cd ../
rm -v /tmp/elogind.tgz

# configure
meson setup \
	-Dbuildtype=debug \
	--localstatedir /var/lib \
	--libdir lib64 \
	--libexecdir=lib/elogind \
	--localstatedir=/var \
	--prefix /usr \
	--sysconfdir /etc \
	--wrap-mode nodownload \
	-Db_lto=false  \
	-Db_pch=false \
	-Dwerror=false \
	-Dudevrulesdir=/usr/lib/udev/rules.d \
	-Dbashcompletiondir=/usr/share/bash-completion/completions \
	-Dman=auto \
	-Dsmack=true \
	-Dcgroup-controller=openrc \
	-Ddefault-hierarchy=unified \
	-Ddefault-kill-user-processes=false \
	-Dacl=disabled \
	-Daudit=disabled \
	-Dhtml=disabled \
	-Dpam=enabled \
	-Dpamlibdir=/lib64/security \
	-Dselinux=disabled \
	-Dtests=false \
	-Dutmp=true \
	-Dmode=release \
	-Dhalt-path=/sbin/halt \
	-Dkexec-path=/usr/sbin/kexec \
	-Dnologin-path=/sbin/nologin \
	-Dpoweroff-path=/sbin/poweroff \
	-Dreboot-path=/sbin/reboot \
	build \
	src

# compile, install, and clean up after build
ninja -C build -j${CPUC} && ninja -C build install && rm -r /tmp/elogind
