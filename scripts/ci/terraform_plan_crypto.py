"""Authenticated encryption for Terraform execution plans."""

import argparse
import base64
import os
from pathlib import Path

from cryptography.hazmat.primitives.ciphers.aead import AESGCM


NONCE_SIZE = 12


def load_key() -> bytes:
    encoded_key = os.environ["TFPLAN_ENCRYPTION_KEY"]
    key = base64.b64decode(encoded_key, validate=True)

    if len(key) != 32:
        raise ValueError("Encryption key must be 256 bits")

    return key


def encrypt(source: Path, destination: Path) -> None:
    cipher = AESGCM(load_key())
    nonce = os.urandom(NONCE_SIZE)

    ciphertext = cipher.encrypt(
        nonce,
        source.read_bytes(),
        None,
    )

    destination.write_bytes(nonce + ciphertext)


def decrypt(source: Path, destination: Path) -> None:
    cipher = AESGCM(load_key())
    encrypted_data = source.read_bytes()

    if len(encrypted_data) < NONCE_SIZE + 16:
        raise ValueError("Invalid encrypted plan")

    nonce = encrypted_data[:NONCE_SIZE]
    ciphertext = encrypted_data[NONCE_SIZE:]

    plaintext = cipher.decrypt(
        nonce,
        ciphertext,
        None,
    )

    destination.write_bytes(plaintext)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Encrypt or decrypt Terraform plans"
    )

    parser.add_argument(
        "operation",
        choices=["encrypt", "decrypt"],
    )

    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)

    args = parser.parse_args()

    if args.operation == "encrypt":
        encrypt(args.source, args.destination)
    else:
        decrypt(args.source, args.destination)


if __name__ == "__main__":
    main()