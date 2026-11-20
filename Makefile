# Build all EspressoCake BOFs for bof-espressocake.
# Requires: x86_64-w64-mingw32-gcc, i686-w64-mingw32-gcc (MinGW-w64)
#
# Upstreams:
#   toggle_token_privileges_bof       — https://github.com/EspressoCake/Toggle_Token_Privileges_BOF
#   screenshotbof                     — https://github.com/EspressoCake/ScreenshotBOF (MIT)
#   defender_exclusions-bof           — https://github.com/EspressoCake/Defender_Exclusions-BOF
#   defender_exclusions_creator_bof   — https://github.com/EspressoCake/Defender-Exclusions-Creator-BOF
#   readremoteprocesscommandline_bof  — https://github.com/EspressoCake/ReadRemoteProcessCommandline_BOF (x64 only)
#   cidentifyservicedependencies_bof  — https://github.com/EspressoCake/cIdentifyServiceDependencies_BOF
#
# Each tool has its own upstream conventions; per-tool targets reproduce them.

CC_x64 := x86_64-w64-mingw32-gcc
CC_x86 := i686-w64-mingw32-gcc
OUTBASE := pack/module_source/bof

.PHONY: all clean list toggle_token_privileges_bof screenshotbof defender_exclusions-bof defender_exclusions_creator_bof readremoteprocesscommandline_bof cidentifyservicedependencies_bof

all: toggle_token_privileges_bof screenshotbof defender_exclusions-bof defender_exclusions_creator_bof readremoteprocesscommandline_bof cidentifyservicedependencies_bof
	@echo "Done. All EspressoCake BOFs built."

# --- EspressoCake/Toggle_Token_Privileges_BOF ---
toggle_token_privileges_bof:
	@echo "Building toggle_token_privileges_bof"
	@mkdir -p $(OUTBASE)/privesc/toggle_token_privileges_bof
	$(CC_x64) -Wall -o $(OUTBASE)/privesc/toggle_token_privileges_bof/toggle_privileges_bof.x64.o \
		-c src/toggle_token_privileges_bof/main.c -masm=intel

# --- EspressoCake/ScreenshotBOF ---
screenshotbof:
	@echo "Building screenshotbof"
	@mkdir -p $(OUTBASE)/collection/screenshotbof
	$(CC_x64) -o $(OUTBASE)/collection/screenshotbof/ScreenshotBOF.x64.o \
		-Os -c src/screenshotbof/entry.cpp -DBOF
	$(CC_x86) -o $(OUTBASE)/collection/screenshotbof/ScreenshotBOF.x86.o \
		-Os -c src/screenshotbof/entry.cpp -DBOF

# --- EspressoCake/Defender_Exclusions-BOF ---
defender_exclusions-bof:
	@echo "Building defender_exclusions-bof"
	@mkdir -p $(OUTBASE)/situational_awareness/defender_exclusions-bof
	$(CC_x64) -Wno-unused-variable -Wno-write-strings \
		-o $(OUTBASE)/situational_awareness/defender_exclusions-bof/cEnumerateDefender.x64.o \
		-c src/defender_exclusions-bof/cEnumerateDefender.cpp -masm=intel
	$(CC_x86) -Wno-unused-variable -Wno-write-strings \
		-o $(OUTBASE)/situational_awareness/defender_exclusions-bof/cEnumerateDefender.x86.o \
		-c src/defender_exclusions-bof/cEnumerateDefender.cpp -masm=intel

# --- EspressoCake/Defender-Exclusions-Creator-BOF ---
defender_exclusions_creator_bof:
	@echo "Building defender_exclusions_creator_bof"
	@mkdir -p $(OUTBASE)/management/defender_exclusions_creator_bof
	$(CC_x64) -Wno-unused-variable -Wno-write-strings -Wno-conversion-null \
		-o $(OUTBASE)/management/defender_exclusions_creator_bof/cGenerateDefenderExclusion.x64.o \
		-c src/defender_exclusions_creator_bof/cGenerateDefenderExclusion.cpp -masm=intel
	$(CC_x86) -Wno-unused-variable -Wno-write-strings -Wno-conversion-null \
		-o $(OUTBASE)/management/defender_exclusions_creator_bof/cGenerateDefenderExclusion.x86.o \
		-c src/defender_exclusions_creator_bof/cGenerateDefenderExclusion.cpp -masm=intel

# --- EspressoCake/ReadRemoteProcessCommandline_BOF ---
readremoteprocesscommandline_bof:
	@echo "Building readremoteprocesscommandline_bof"
	@mkdir -p $(OUTBASE)/situational_awareness/readremoteprocesscommandline_bof
	$(CC_x64) -Wno-unused-variable -Wno-int-to-pointer-cast \
		-o $(OUTBASE)/situational_awareness/readremoteprocesscommandline_bof/remote_process_commandline.x64.o \
		-c src/readremoteprocesscommandline_bof/remote_process_commandline.c -masm=intel

# --- EspressoCake/cIdentifyServiceDependencies_BOF ---
cidentifyservicedependencies_bof:
	@echo "Building cidentifyservicedependencies_bof"
	@mkdir -p $(OUTBASE)/situational_awareness/cidentifyservicedependencies_bof
	$(CC_x64) -Wno-unused-variable -Wno-write-strings \
		-o $(OUTBASE)/situational_awareness/cidentifyservicedependencies_bof/cIdentifyServiceDependencies.x64.o \
		-c src/cidentifyservicedependencies_bof/main.cpp -masm=intel
	$(CC_x86) -Wno-unused-variable -Wno-write-strings \
		-o $(OUTBASE)/situational_awareness/cidentifyservicedependencies_bof/cIdentifyServiceDependencies.x86.o \
		-c src/cidentifyservicedependencies_bof/main.cpp -masm=intel

clean:
	find $(OUTBASE) -name '*.o' -delete
	@echo "Cleaned."

list:
	@for d in src/*/; do echo $$(basename $$d); done
