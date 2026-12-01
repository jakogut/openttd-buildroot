include $(sort $(wildcard $(BR2_EXTERNAL_OPENTTD_PATH)/package/*/*.mk))

ifeq ($(BR2_PACKAGE_OPENTTD)$(BR2_TOOLCHAIN_EMSCRIPTEN),yy)
define OPENTTD_PATCH_FONTCONFIG
	$(APPLY_PATCHES) $(@D) $(BR2_EXTERNAL_OPENTTD_PATH)/patches \
		0001-fontconfig-Respect-the-Emscripten-thread-ABI.patch
endef
FONTCONFIG_POST_PATCH_HOOKS += OPENTTD_PATCH_FONTCONFIG
endif
