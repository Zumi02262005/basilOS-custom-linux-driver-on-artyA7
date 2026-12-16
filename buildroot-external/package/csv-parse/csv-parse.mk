################################################################################
#
# csv-parse  (Phase 2 milestone: your first package)
#
################################################################################
CSV_PARSE_VERSION = 1.0
CSV_PARSE_SITE = $(BR2_EXTERNAL_JC_ARTY_PATH)/..
CSV_PARSE_SITE_METHOD = local

# %TODO(P2): write CSV_PARSE_BUILD_CMDS and CSV_PARSE_INSTALL_TARGET_CMDS.
#   Model them on package/mailbox-logger/mailbox-logger.mk; the Makefile is in
#   phase0/csv_parse and takes CC from $(TARGET_CONFIGURE_OPTS).

$(eval $(generic-package))
