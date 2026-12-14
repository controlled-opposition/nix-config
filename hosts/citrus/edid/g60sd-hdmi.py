"""Expose this G60SD's native CTA Type VII timings in standalone DisplayID 1.2.

Linux 7.2's add_displayid_detailed_modes walks standalone DisplayID extensions,
not the Type VII timing blocks embedded in CTA. Keep the native CTA data and
120 Hz preferred mode; duplicate the high-refresh timings without inventing any.
Hide 12-bit DSC to work around AMDGPU's equality-based bpc_supported conversion,
which otherwise enables 12-bit DSC but incorrectly disables 10-bit DSC.
"""

import sys
from pathlib import Path

EDID_BLOCK_SIZE = 128
NATIVE_EDID_SIZE = 384
NATIVE_HEADER = bytes.fromhex("00ffffffffffff00")
MONITOR_ID = bytes.fromhex("4c2dc275")
HDMI_EXT_OVERRIDE = bytes.fromhex("020353f0e27802")
CTA_TIMING_HEADER = bytes.fromhex("020349f0")
HDMI_DSC_PREFIX = bytes.fromhex("6dd85dc4")
CTA_EXTENDED_TAG = 7
CTA_TYPE_VII_TAG = b"\x22"
CTA_TYPE_VII_LENGTH = 22
CTA_TYPE_VII_REVISION = 2
CLOCK_STEP_KHZ = 10
EXPECTED_CLOCKS_KHZ = [937750, 1667170, 1111250]
PREFERRED_CLOCK_KHZ = 555720
NATIVE_DSC_FLAGS = 0xC3
PATCHED_DSC_FLAGS = 0xC1
DSC_12BPC_MASK = 0x02
PATCHED_OFFSETS = {134, 174, 255}


def checksum(block: bytearray) -> None:
    block[-1] = (-sum(block[:-1])) & 0xFF


def has_invalid_block_checksum(edid: bytes | bytearray) -> bool:
    return any(
        sum(edid[i : i + EDID_BLOCK_SIZE]) % 256
        for i in range(0, len(edid), EDID_BLOCK_SIZE)
    )


def validate_native(native: bytes) -> None:
    if len(native) != NATIVE_EDID_SIZE or native[:8] != NATIVE_HEADER:
        raise ValueError("Expected the captured three-block G60SD HDMI EDID")
    if native[8:12] != MONITOR_ID:
        raise ValueError("Unexpected monitor manufacturer/product")
    if has_invalid_block_checksum(native):
        raise ValueError("Invalid native EDID checksum")
    if native[126] != 1 or native[128:135] != HDMI_EXT_OVERRIDE:
        raise ValueError("Unexpected native HDMI extension-count override")


def parse_type_vii_timing(payload: bytes) -> bytearray:
    if len(payload) != CTA_TYPE_VII_LENGTH or payload[1] != CTA_TYPE_VII_REVISION:
        raise ValueError("Unexpected CTA Type VII timing layout")
    timing = bytearray(payload[2:])
    clock_khz = int.from_bytes(timing[:3], "little") + 1
    if clock_khz % CLOCK_STEP_KHZ:
        raise ValueError("Clock cannot be represented exactly in Type I")
    # Type VII uses 1 kHz units; Type I uses 10 kHz. Both encode N-1.
    timing[:3] = (clock_khz // CLOCK_STEP_KHZ - 1).to_bytes(3, "little")
    return timing


def extract_cta_timings(cta: bytes) -> list[bytearray]:
    if cta[:4] != CTA_TIMING_HEADER:
        raise ValueError("Unexpected native timing extension")
    timings: list[bytearray] = []
    offset = 4
    while offset < cta[2]:
        header = cta[offset]
        length = header & 0x1F
        if offset + 1 + length > cta[2]:
            raise ValueError("Truncated CTA data block")
        payload = cta[offset + 1 : offset + 1 + length]
        if header >> 5 == CTA_EXTENDED_TAG and payload[:1] == CTA_TYPE_VII_TAG:
            timings.append(parse_type_vii_timing(payload))
        offset += length + 1
    clocks = [
        int.from_bytes(t[:3], "little") * CLOCK_STEP_KHZ + CLOCK_STEP_KHZ
        for t in timings
    ]
    if clocks != EXPECTED_CLOCKS_KHZ:
        raise ValueError("Expected native 1080p360, 1440p360 and 1440p240 timings")
    return timings


def build_displayid_extension(native: bytes, timings: list[bytearray]) -> bytearray:
    # Retain the native 120 Hz preference, with identical porches to 360 Hz.
    preferred = bytearray(timings[1])
    preferred[:3] = (PREFERRED_CLOCK_KHZ // CLOCK_STEP_KHZ - 1).to_bytes(3, "little")
    preferred[3] |= 0x80
    all_timings = [preferred, *timings]
    # Display parameters: native image size, QHD panel, audio, gamma 2.2,
    # 16:9 aspect, 10-bit panel (also advertised by this monitor over DP).
    parameters = (
        bytes([0x01, 0x00, 12])
        + (native[21] * 100).to_bytes(2, "little")
        + (native[22] * 100).to_bytes(2, "little")
        + (2560).to_bytes(2, "little")
        + (1440).to_bytes(2, "little")
        + bytes([0x80, native[23], 78, 0x99])
    )
    payload = parameters + bytes([0x03, 0x01, 80]) + b"".join(all_timings)
    extension = bytearray(EDID_BLOCK_SIZE)
    extension[:5] = bytes([0x70, 0x12, len(payload), 0x03, 0x00])
    extension[5 : 5 + len(payload)] = payload
    inner_checksum = 5 + len(payload)
    extension[inner_checksum] = (-sum(extension[1:inner_checksum])) & 0xFF
    checksum(extension)
    if sum(extension[1 : inner_checksum + 1]) % 256:
        raise ValueError("Invalid generated DisplayID checksum")
    return extension


def patch_first_cta(native: bytes, result: bytearray) -> None:
    # HDMI Forum count override requires the base count to remain one.
    result[134] = 3
    # Linux 7.2 populate_hdmi_info_from_connector tests bpc_supported == 10
    # versus == 12, while drm_parse_dsc_info records the highest supported bpc.
    # Advertising both makes AMDGPU reject 10-bit DSC. Advertise only 10-bit
    # DSC until the driver handles lower depths too; leave TMDS deep color alone.
    # https://github.com/torvalds/linux/blob/v7.2/drivers/gpu/drm/amd/display/amdgpu_dm/amdgpu_dm_helpers.c
    if native[163:167] != HDMI_DSC_PREFIX or native[174] != NATIVE_DSC_FLAGS:
        raise ValueError("Unexpected native HDMI Forum DSC capability block")
    result[174] &= ~DSC_12BPC_MASK  # DRM_EDID_DSC_12BPC; retain DSC_10BPC and DSC_1P2.
    first_cta = result[EDID_BLOCK_SIZE : EDID_BLOCK_SIZE * 2]
    checksum(first_cta)
    result[EDID_BLOCK_SIZE : EDID_BLOCK_SIZE * 2] = first_cta


def verify_patched_edid(native: bytes, result: bytearray) -> None:
    if result[174] != PATCHED_DSC_FLAGS:
        raise ValueError("Expected 10-bit DSC without 12-bit DSC")
    if any(
        a != b and i not in PATCHED_OFFSETS
        for i, (a, b) in enumerate(zip(native, result[: len(native)], strict=True))
    ):
        raise ValueError("Native capabilities or timings unexpectedly changed")
    if has_invalid_block_checksum(result):
        raise ValueError("Invalid generated EDID checksum")


def patch(native: bytes) -> bytearray:
    validate_native(native)
    timings = extract_cta_timings(native[EDID_BLOCK_SIZE * 2 : NATIVE_EDID_SIZE])
    extension = build_displayid_extension(native, timings)
    result = bytearray(native)
    patch_first_cta(native, result)
    result.extend(extension)
    verify_patched_edid(native, result)
    return result


if __name__ == "__main__":
    source, destination = map(Path, sys.argv[1:])
    destination.write_bytes(patch(source.read_bytes()))
