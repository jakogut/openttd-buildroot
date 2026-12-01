################################################################################
#
# opengfx
#
################################################################################

OPENGFX_VERSION = 7.1
OPENGFX_SITE = https://cdn.openttd.org/opengfx-releases/$(OPENGFX_VERSION)
OPENGFX_SOURCE = opengfx-$(OPENGFX_VERSION)-all.zip
OPENGFX_ACTUAL_SOURCE_TARBALL = opengfx-$(OPENGFX_VERSION)-source.tar.xz
OPENGFX_LICENSE = GPL-2.0
OPENGFX_LICENSE_FILES = license.txt

# OpenTTD can read the tar inside the distribution zip directly.
define OPENGFX_EXTRACT_CMDS
	$(UNZIP) -o $(OPENGFX_DL_DIR)/$(OPENGFX_SOURCE) -d $(@D)
	$(TAR) -xf $(@D)/opengfx-$(OPENGFX_VERSION).tar -C $(@D) \
		--strip-components=1 opengfx-$(OPENGFX_VERSION)/license.txt
endef

define OPENGFX_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/opengfx-$(OPENGFX_VERSION).tar \
		$(TARGET_DIR)/usr/share/games/openttd/baseset/opengfx.tar
endef

$(eval $(generic-package))
