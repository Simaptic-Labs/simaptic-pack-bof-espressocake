import base64

from simaptic.server.core.module_context import ModuleContext
from simaptic.server.core.module_models import ModuleResult
from simaptic.server.utils.bof_packer import Packer

# Upstream cEnumerateDefender.cpp uses iEnumerationOption - 1 as an index into
# { FOLDER, PROCESS, EXTENSION }, so the values start from 1.
_ENUMERATION_MAP = {"path": 1, "process": 2, "extension": 3}


class Module:
    @staticmethod
    def generate(context: ModuleContext) -> ModuleResult:

        arch = context.params.get("Architecture", "x64").lower()
        enumeration_option = (
            context.params.get("EnumerationOption", "path").strip().lower()
        )
        enumeration_int = _ENUMERATION_MAP.get(enumeration_option, 1)

        obj_path = context.module.bof.x86 if arch == "x86" else context.module.bof.x64
        bof_data = context.read_source_bytes(obj_path)
        b64_bof_data = base64.b64encode(bof_data).decode("utf-8")

        packer = Packer()
        packer.addint(enumeration_int)

        output = context.main_menu.modulesv2.format_bof_output(
            bof_data_b64=b64_bof_data,
            hex_data=packer.getbuffer_data(),
            beacon_language=context.beacon_language,
            obfuscate=context.obfuscate,
        )
        if isinstance(output, ModuleResult):
            return output
        return ModuleResult(data=output)
