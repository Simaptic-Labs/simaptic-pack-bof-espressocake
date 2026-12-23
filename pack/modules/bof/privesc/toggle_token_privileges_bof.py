import base64

from simaptic.server.core.exceptions import ModuleValidationException
from simaptic.server.core.module_context import ModuleContext
from simaptic.server.core.module_models import ModuleResult
from simaptic.server.utils.bof_packer import Packer


class Module:
    @staticmethod
    def generate(context: ModuleContext) -> ModuleResult:

        action = context.params.get("Action", "enable").strip().lower()
        privilege_index = int(context.params.get("PrivilegeIndex", "20") or "20")
        if not 1 <= privilege_index <= 36:
            raise ModuleValidationException(f"PrivilegeIndex must be 1-36, got {privilege_index}")

        entry_point = "enable" if action == "enable" else "disable"

        bof_data = context.read_source_bytes(context.module.bof.x64)
        b64_bof_data = base64.b64encode(bof_data).decode("utf-8")

        packer = Packer()
        packer.addint(privilege_index)

        output = context.main_menu.modulesv2.format_bof_output(
            bof_data_b64=b64_bof_data,
            hex_data=packer.getbuffer_data(),
            beacon_language=context.beacon_language,
            obfuscate=context.obfuscate,
            entry_point=entry_point,
        )
        if isinstance(output, ModuleResult):
            return output
        return ModuleResult(data=output)
