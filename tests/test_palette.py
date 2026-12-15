"""Inspect the Delphi .dcr as Win32 resources without a RAD Studio dependency."""
from pathlib import Path
from struct import unpack_from
import unittest
import zlib

ROOT = Path(__file__).resolve().parents[1]


class ComponentPalette(unittest.TestCase):
    def test_resources(self):
        data = (ROOT/"delphi/ArgwsPalette.dcr").read_bytes()
        entries = {}
        offset = 32
        while offset < len(data):
            size, header, marker, kind = unpack_from("<IIHH", data, offset)
            self.assertEqual(marker, 65535)
            self.assertGreater(header, 28)
            self.assertGreater(size, 0)
            name = data[offset+12:offset+header-16].decode("utf-16le").rstrip("\0")
            self.assertNotIn((kind, name), entries)
            start = offset+header
            entries[kind,name] = data[start:start+size]
            offset = start+((size+3) & ~3)
        self.assertEqual(offset,len(data))
        self.assertEqual(len(entries),14)
        for name in ("TARGWSBANKING", "TARGWSBANKINGMANAGER"):
            for pixels in (16,24,32,128):
                key = name + ("" if pixels == 24 else str(pixels))
                if pixels < 128:
                    bmp = entries[2,key]
                    self.assertEqual(unpack_from("<IIIHH",bmp), (40,pixels,pixels,1,24))
                    self.assertEqual(len(bmp),40+pixels*pixels*3)
                    self.assertEqual(bmp[40:43], b"\xff\x00\xff")
                    self.assertGreater(len(set(bmp[40:])), 5)
                png = entries[10,key+"_PNG"]
                self.assertEqual(png[:8], b"\x89PNG\r\n\x1a\n")
                self.assertEqual(unpack_from(">IIBB",png,16), (pixels,pixels,8,6))
                pos = 8
                while pos < len(png):
                    end = pos+8+unpack_from(">I",png,pos)[0]
                    self.assertEqual(zlib.crc32(png[pos+4:end]), unpack_from(">I",png,end)[0])
                    pos = end+4
                self.assertEqual(pos,len(png))
        self.assertNotEqual(entries[10,"TARGWSBANKING_PNG"],entries[10,"TARGWSBANKINGMANAGER_PNG"])
        self.assertIn("{$R ArgwsPalette.dcr}", (ROOT/"delphi/ArgwsRegister.pas").read_text())
        self.assertIn('File "../delphi/ArgwsPalette.dcr"', (ROOT/"installer/setup.nsi").read_text())
