import csv
import re
import sys
from pathlib import Path

SEPARATOR = re.compile(r"\t+| {2,}")

def parse_card(line):
    parts = SEPARATOR.split(line.strip(), maxsplit=1)
    if len(parts) != 2:
        return None

    front, back = (part.strip() for part in parts)
    if not front or not back:
        return None

    return [front, back]


def read_cards(input_file):
    cards = []
    invalid_lines = []

    for line_number, line in enumerate(
        Path(input_file).read_text(encoding="utf-8").splitlines(), start=1
    ):
        if not line.strip():
            continue

        card = parse_card(line)
        if card is None:
            invalid_lines.append(line_number)
        else:
            cards.append(card)

    return cards, invalid_lines


def write_cards(output_file, cards):
    with open(output_file, "w", encoding="utf-8-sig", newline="") as file:
        csv.writer(file).writerows(cards)


def convert(input_file, output_file):
    cards, invalid_lines = read_cards(input_file)
    write_cards(output_file, cards)

    print(f"Wrote {len(cards)} cards to {output_file}.")
    if invalid_lines:
        lines = ", ".join(map(str, invalid_lines))
        print(f"Skipped lines without a front/back separator: {lines}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: python make_anki.py input.txt output.csv")
        sys.exit(1)

    convert(sys.argv[1], sys.argv[2])

