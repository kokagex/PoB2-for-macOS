import os, struct, sys, unittest
import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
import convert_tree_dds as c


def rgba_dds(w, h, layers):
    header = bytearray(148)
    header[0:4] = b"DDS "
    struct.pack_into("<I", header, 12, h)
    struct.pack_into("<I", header, 16, w)
    header[84:88] = b"DX10"
    struct.pack_into("<I", header, 128, 28)
    struct.pack_into("<I", header, 140, len(layers))
    return bytes(header) + b"".join(l.astype(np.uint8).tobytes() for l in layers)


class ParseDdsCoords(unittest.TestCase):
    def test_reads_layer_numbers_and_sub_rects_with_both_key_styles(self):
        txt = """\tddsCoords={
\t\t["a_4_4_RGBA.dds.zst"]={
\t\t\t["Art/Icon.dds"]=2,
\t\t\tFrameAllocated=1
\t\t},
\t\t["b_4_4_RGBA.dds.zst"]={
\t\t\tAscendancyMiddle={
\t\t\t\t[1]=1,
\t\t\t\t[2]=0,
\t\t\t\t[3]=2,
\t\t\t\t[4]=3,
\t\t\t\t[5]=2
\t\t\t}
\t\t}
\t},"""
        sheets, _ = c.parse_ddscoords(txt)
        self.assertEqual({"Art/Icon.dds": 2, "FrameAllocated": 1}, sheets["a_4_4_RGBA.dds.zst"])
        self.assertEqual({"AscendancyMiddle": (1, 0, 2, 3, 2)}, sheets["b_4_4_RGBA.dds.zst"])


class TilePixels(unittest.TestCase):
    def test_sub_rect_is_cropped_from_its_layer_and_layer_number_returns_whole_layer(self):
        layer1 = np.zeros((4, 4, 4))
        layer2 = np.arange(64).reshape(4, 4, 4) % 256
        raw = rgba_dds(4, 4, [layer1, layer2])
        crop = c.tile_pixels(raw, (1, 0, 2, 3, 2))
        self.assertEqual((3, 2, 4), crop.shape)
        np.testing.assert_array_equal(layer2[0:3, 1:3], crop)
        np.testing.assert_array_equal(layer2, c.tile_pixels(raw, 2))


if __name__ == "__main__":
    unittest.main()
