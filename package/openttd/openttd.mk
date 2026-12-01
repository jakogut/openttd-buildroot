################################################################################
#
# openttd
#
################################################################################

OPENTTD_VERSION = 15.3
OPENTTD_SITE = https://cdn.openttd.org/openttd-releases/$(OPENTTD_VERSION)
OPENTTD_SOURCE = openttd-$(OPENTTD_VERSION)-source.tar.xz
OPENTTD_LICENSE = GPL-2.0, Zlib (Squirrel and MD5), \
	MIT (fmt, JSON and social integration), BSD-2-Clause or CC0-1.0 (Monocypher), \
	OFL-1.1 (OpenTTD fonts)
OPENTTD_LICENSE_FILES = COPYING.md README.md src/3rdparty/squirrel/COPYRIGHT \
	src/3rdparty/md5/md5.h src/3rdparty/fmt/LICENSE.rst \
	src/3rdparty/nlohmann/LICENSE.MIT src/3rdparty/openttd_social_integration_api/LICENSE \
	src/3rdparty/monocypher/LICENCE.md media/baseset/OFL.txt
OPENTTD_SUPPORTS_IN_SOURCE_BUILD = NO
OPENTTD_DEPENDENCIES = host-openttd dejavu fontconfig freetype libpng opengfx sdl2 xz zlib
OPENTTD_CONF_OPTS = \
	-DCMAKE_DISABLE_FIND_PACKAGE_Allegro=ON \
	-DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON \
	-DCMAKE_DISABLE_FIND_PACKAGE_Grfcodec=ON \
	-DCMAKE_INSTALL_BINDIR=bin \
	-DHOST_BINARY_DIR=$(HOST_OPENTTD_BUILDDIR)
OPENTTD_BUILD_OPTS = --target openttd

# The four bundled fonts carry the same copyright and OFL in their name tables.
define OPENTTD_COPY_FONT_LICENSE
	$(INSTALL) -m 0644 $(OPENTTD_PKGDIR)/OFL.txt $(OPENTTD_DIR)/media/baseset/OFL.txt
endef
OPENTTD_PRE_LEGAL_INFO_HOOKS += OPENTTD_COPY_FONT_LICENSE

HOST_OPENTTD_LICENSE = GPL-2.0, MIT (fmt)
HOST_OPENTTD_LICENSE_FILES = COPYING.md src/3rdparty/fmt/LICENSE.rst
HOST_OPENTTD_CONF_OPTS = \
	-DOPTION_TOOLS_ONLY=ON \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON
HOST_OPENTTD_BUILD_OPTS = --target tools
# The cross-build imports the generators from their native CMake build tree.
HOST_OPENTTD_INSTALL_CMDS = :

ifeq ($(BR2_PACKAGE_FLUIDSYNTH),y)
OPENTTD_DEPENDENCIES += fluidsynth
else
OPENTTD_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_Fluidsynth=ON
endif

ifeq ($(BR2_PACKAGE_ICU),y)
OPENTTD_DEPENDENCIES += icu
OPENTTD_LICENSE += , Unicode-DFS-2016 (ICU script runs)
OPENTTD_LICENSE_FILES += src/3rdparty/icu/LICENSE
else
OPENTTD_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_ICU=ON
endif

ifeq ($(BR2_PACKAGE_ICU)$(BR2_PACKAGE_HARFBUZZ),yy)
OPENTTD_DEPENDENCIES += harfbuzz
else
OPENTTD_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_Harfbuzz=ON
endif

ifeq ($(BR2_PACKAGE_LZO),y)
OPENTTD_DEPENDENCIES += lzo
else
OPENTTD_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_LZO=ON
endif

ifeq ($(BR2_PACKAGE_OPUSFILE),y)
OPENTTD_DEPENDENCIES += opusfile
else
OPENTTD_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_OpusFile=ON
endif

ifeq ($(BR2_TOOLCHAIN_EMSCRIPTEN),y)
OPENTTD_INSTALL_TARGET = NO
OPENTTD_INSTALL_IMAGES = YES
OPENTTD_WEB_FLAGS = -sMINIFY_HTML=0 \
	--preload-file $(TARGET_DIR)/usr/share/games/openttd/baseset/opengfx.tar@/baseset/opengfx.tar \
	--preload-file $(TARGET_DIR)/etc/fonts@/etc/fonts \
	--preload-file $(TARGET_DIR)/usr/share/fonts/dejavu/DejaVuSans.ttf@/usr/share/fonts/dejavu/DejaVuSans.ttf

# Fontconfig's CMake finder omits its private dependencies when linking statically.
OPENTTD_CONF_OPTS += \
	-DOPTION_USE_EMSCRIPTEN_PORTS=OFF \
	-DCMAKE_CXX_STANDARD_LIBRARIES="`$(PKG_CONFIG_HOST_BINARY) --libs fontconfig`" \
	-DCMAKE_EXE_LINKER_FLAGS="$(TARGET_LDFLAGS) $(OPENTTD_WEB_FLAGS)"

# Relink on rebuild so Emscripten repacks every --preload-file input.
define OPENTTD_RELINK_WEB_BUNDLE
	$(RM) $(OPENTTD_BUILDDIR)/openttd.html
endef
OPENTTD_PRE_BUILD_HOOKS += OPENTTD_RELINK_WEB_BUNDLE

define OPENTTD_INSTALL_IMAGES_CMDS
	$(INSTALL) -D -m 0644 -t $(BINARIES_DIR)/openttd \
		$(addprefix $(OPENTTD_BUILDDIR)/openttd.,html js wasm data)
endef
else
OPENTTD_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_unofficial-breakpad=ON

ifeq ($(BR2_PACKAGE_LIBCURL),y)
OPENTTD_DEPENDENCIES += libcurl
else
OPENTTD_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_CURL=ON
endif

ifeq ($(BR2_PACKAGE_SDL2_OPENGL),y)
OPENTTD_DEPENDENCIES += libgl
OPENTTD_LICENSE += , MIT (Khronos OpenGL headers)
OPENTTD_LICENSE_FILES += src/3rdparty/opengl/khrplatform.h
else
OPENTTD_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_OpenGL=ON
endif
endif

$(eval $(cmake-package))
$(eval $(host-cmake-package))
