"""Generateur PDF minimal (texte seul, polices standard Helvetica) pour le bon de commande.

Evite une dependance (reportlab) pour un document tabulaire simple. Les caracteres
sont encodes en WinAnsi (cp1252) : accents francais pris en charge, le reste
est remplace par « ? ».
"""
PAGE_WIDTH, PAGE_HEIGHT = 595, 842  # A4 en points
MARGIN = 50
LINE_GAP = 1.45


def _escape(text):
    raw = str(text).encode("cp1252", errors="replace").decode("latin-1")
    return raw.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


class PdfDocument:
    """Texte positionne ligne a ligne ; `row()` aligne des colonnes a des abscisses fixes."""

    def __init__(self):
        self.pages = []
        self._ops = []
        self._y = PAGE_HEIGHT - MARGIN

    def _ensure_room(self, height):
        if self._y - height < MARGIN:
            self.pages.append(self._ops)
            self._ops = []
            self._y = PAGE_HEIGHT - MARGIN

    def _text(self, x, y, text, size, bold):
        font = "F2" if bold else "F1"
        self._ops.append(f"BT /{font} {size} Tf {x:.1f} {y:.1f} Td ({_escape(text)}) Tj ET")

    def line(self, text="", *, size=10, bold=False):
        self.row([(MARGIN, text)], size=size, bold=bold)

    def row(self, cells, *, size=10, bold=False):
        """`cells` : liste de `(x, texte)`."""
        height = size * LINE_GAP
        self._ensure_room(height)
        self._y -= height
        for x, text in cells:
            if text not in (None, ""):
                self._text(x, self._y, text, size, bold)

    def rule(self):
        self._ensure_room(8)
        self._y -= 6
        self._ops.append(f"0.8 G {MARGIN} {self._y:.1f} m {PAGE_WIDTH - MARGIN} {self._y:.1f} l S 0 G")

    def spacer(self, height=8):
        self._ensure_room(height)
        self._y -= height

    def render(self):
        pages = [*self.pages, self._ops]
        objects = []  # contenu des objets 1..n

        def add(body):
            objects.append(body)
            return len(objects)

        catalog = add(None)
        pages_obj = add(None)
        font_regular = add(
            b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>"
        )
        font_bold = add(
            b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold "
            b"/Encoding /WinAnsiEncoding >>"
        )
        page_ids = []
        for ops in pages:
            stream = "\n".join(ops).encode("latin-1")
            content = add(
                b"<< /Length " + str(len(stream)).encode() + b" >>\nstream\n" + stream
                + b"\nendstream"
            )
            page_ids.append(add(
                (
                    f"<< /Type /Page /Parent {pages_obj} 0 R /MediaBox [0 0 {PAGE_WIDTH} "
                    f"{PAGE_HEIGHT}] /Resources << /Font << /F1 {font_regular} 0 R "
                    f"/F2 {font_bold} 0 R >> >> /Contents {content} 0 R >>"
                ).encode()
            ))
        objects[catalog - 1] = f"<< /Type /Catalog /Pages {pages_obj} 0 R >>".encode()
        kids = " ".join(f"{pid} 0 R" for pid in page_ids)
        objects[pages_obj - 1] = (
            f"<< /Type /Pages /Kids [{kids}] /Count {len(page_ids)} >>".encode()
        )

        out = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
        offsets = []
        for index, body in enumerate(objects, start=1):
            offsets.append(len(out))
            out += f"{index} 0 obj\n".encode() + body + b"\nendobj\n"
        xref = len(out)
        out += f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n".encode()
        for offset in offsets:
            out += f"{offset:010d} 00000 n \n".encode()
        out += (
            f"trailer\n<< /Size {len(objects) + 1} /Root {catalog} 0 R >>\n"
            f"startxref\n{xref}\n%%EOF\n"
        ).encode()
        return bytes(out)
