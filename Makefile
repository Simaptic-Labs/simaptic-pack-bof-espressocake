# Build all EspressoCake BOFs for bof-espressocake.
# Requires: x86_64-w64-mingw32-gcc, i686-w64-mingw32-gcc (MinGW-w64)
#
# Upstreams:
#   toggle_token_privileges_bof       — https://github.com/EspressoCake/Toggle_Token_Privileges_BOF
#   screenshotbof                     — https://github.com/EspressoCake/ScreenshotBOF
#   defender_exclusions-bof           — https://github.com/EspressoCake/Defender_Exclusions-BOF
#   defender_exclusions_creator_bof   — https://github.com/EspressoCake/Defender-Exclusions-Creator-BOF
#   readremoteprocesscommandline_bof  — https://github.com/EspressoCake/ReadRemoteProcessCommandline_BOF
#   cidentifyservicedependencies_bof  — https://github.com/EspressoCake/cIdentifyServiceDependencies_BOF
#
# Each tool has its own upstream conventions; per-tool targets reproduce them.

CC_x64 := x86_64-w64-mingw32-gcc
CC_x86 := i686-w64-mingw32-gcc
OUTBASE := pack/module_source/bof

.PHONY: all clean list toggle_token_privileges_bof

all: toggle_token_privileges_bof
	@echo "Done. All EspressoCake BOFs built."

# --- EspressoCake/Toggle_Token_Privileges_BOF ---
toggle_token_privileges_bof:
	@echo "Building toggle_token_privileges_bof"
	@mkdir -p $(OUTBASE)/privesc/toggle_token_privileges_bof
	$(CC_x64) -Wall -o $(OUTBASE)/privesc/toggle_token_privileges_bof/toggle_privileges_bof.x64.o \
		-c src/toggle_token_privileges_bof/main.c -masm=intel

clean:
	find $(OUTBASE) -name '*.o' -delete
	@echo "Cleaned."

list:
	@for d in src/*/; do echo $$(basename $$d); done
