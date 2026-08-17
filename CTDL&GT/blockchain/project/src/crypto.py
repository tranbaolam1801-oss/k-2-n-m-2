"""
Mô-đun tiền tố (Crypto)
Chứa các hàm mã hóa cơ bản: SHA256, ECDSA, ...
"""

import hashlib
import hmac
from typing import Tuple, Any, List
from datetime import datetime
import json


class CryptoUtil:
    """Các tiện ích mã hóa cho blockchain"""
    
    @staticmethod
    def sha256(data: bytes) -> str:
        """Tính SHA256 hash của dữ liệu
        
        Args:
            data: Dữ liệu bytes cần hash
            
        Returns:
            Hex string của hash (256 bits)
        """
        return hashlib.sha256(data).hexdigest()
    
    @staticmethod
    def double_sha256(data: bytes) -> str:
        """SHA256(SHA256(data)) - Dùng trong Bitcoin
        
        Args:
            data: Dữ liệu bytes
            
        Returns:
            Hex string của double hash
        """
        first = hashlib.sha256(data).digest()
        return hashlib.sha256(first).hexdigest()
    
    @staticmethod
    def hash_object(obj: dict) -> str:
        """Hash một object Python (để thành JSON trước)
        
        Args:
            obj: Dictionary cần hash
            
        Returns:
            Hex string của hash
        """
        # Convert object to JSON (sorted keys để consistent)
        json_str = json.dumps(obj, sort_keys=True, separators=(',', ':'))
        return CryptoUtil.sha256(json_str.encode('utf-8'))
    
    @staticmethod
    def hash_object_double(obj: dict) -> str:
        """Double SHA256 của một object"""
        json_str = json.dumps(obj, sort_keys=True, separators=(',', ':'))
        return CryptoUtil.double_sha256(json_str.encode('utf-8'))
    
    @staticmethod
    def merkle_root(transactions: list) -> str:
        """Tính Merkle Root của danh sách transaction
        
        Merkle Tree là binary tree của hash
        Leaf nodes: TX hash
        Parent nodes: SHA256(left_hash + right_hash)
        Root: Merkle Root
        
        Args:
            transactions: Danh sách transaction (hoặc hashes)
            
        Returns:
            Hex string của merkle root
        """
        if not transactions:
            return CryptoUtil.sha256(b'empty')
        
        # Hash từng transaction nếu chưa hashed
        current_level = []
        for tx in transactions:
            if isinstance(tx, dict):
                tx_hash = CryptoUtil.hash_object(tx)
            else:
                tx_hash = tx
            current_level.append(tx_hash)
        
        # Build tree bottom-up
        while len(current_level) > 1:
            next_level = []
            
            # Nếu lẻ transaction, duplicate cái cuối
            if len(current_level) % 2 != 0:
                current_level.append(current_level[-1])
            
            # Pair up hashes
            for i in range(0, len(current_level), 2):
                left = current_level[i]
                right = current_level[i + 1]
                
                # Combine: SHA256(left + right)
                combined = left + right
                parent_hash = CryptoUtil.sha256(combined.encode('utf-8'))
                next_level.append(parent_hash)
            
            current_level = next_level
        
        return current_level[0]
    
    @staticmethod
    def count_leading_zeros(hash_hex: str) -> int:
        """Đếm số bit 0 liên tiếp ở đầu của hash (base2)
        
        Args:
            hash_hex: Hex string của hash
            
        Returns:
            Số bit 0 liên tiếp
        """
        # Convert hex to binary
        hash_int = int(hash_hex, 16)
        
        # Tính từ bit cao nhất (MSB)
        zeros = 0
        for i in range(255, -1, -1):
            if hash_int & (1 << i):
                break
            zeros += 1
        
        return zeros
    
    @staticmethod
    def check_pow(hash_value: str, difficulty: int) -> bool:
        """Kiểm tra xem hash có thỏa mãn PoW không
        
        Args:
            hash_value: Hex string của hash
            difficulty: Số leading zeros cần có
            
        Returns:
            True nếu hash valid PoW
        """
        leading_zeros = CryptoUtil.count_leading_zeros(hash_value)
        return leading_zeros >= difficulty
    
    @staticmethod
    def count_leading_zeros(hash_hex: str) -> int:
        """Đếm số bit 0 liên tiếp ở đầu của hash (base2)
        
        Args:
            hash_hex: Hex string của hash
            
        Returns:
            Số bit 0 liên tiếp
        """
        # Convert hex to binary
        hash_int = int(hash_hex, 16)
        
        # Tính từ bit cao nhất (MSB)
        zeros = 0
        for i in range(255, -1, -1):
            if hash_int & (1 << i):
                break
            zeros += 1
        
        return zeros
    
    @staticmethod
    def check_pow(hash_value: str, difficulty: int) -> bool:
        """Kiểm tra xem hash có thỏa mãn PoW không
        
        Args:
            hash_value: Hex string của hash
            difficulty: Số leading zeros cần có
            
        Returns:
            True nếu hash valid PoW
        """
        leading_zeros = CryptoUtil.count_leading_zeros(hash_value)
        return leading_zeros >= difficulty


class SimpleWallet:
    """Simple wallet sử dụng pairs (public, private) key
    
    Trong thực tế, dùng ECDSA secp256k1, nhưng vì đây là demo,
    dùng cách đơn giản hơn.
    """
    
    def __init__(self, private_key: str = None):
        """Khởi tạo wallet
        
        Args:
            private_key: Private key (hex string). 
                        Nếu None, generate random
        """
        if private_key is None:
            import secrets
            self.private_key = secrets.token_hex(32)
        else:
            self.private_key = private_key
        
        # Generate public key từ private key
        # Simplified: công khai = hash của private
        self.public_key = CryptoUtil.sha256(
            self.private_key.encode('utf-8')
        )[:40]  # Short public key
        
        # Address = hash công khai
        self.address = CryptoUtil.sha256(
            self.public_key.encode('utf-8')
        )[:40]
    
    def sign_message(self, message: str) -> str:
        """Ký một message với private key
        
        Args:
            message: Thông điệp để ký
            
        Returns:
            Chữ ký (hex string)
        """
        # Simple signature: HMAC-SHA256
        signature = hmac.new(
            self.private_key.encode('utf-8'),
            message.encode('utf-8'),
            hashlib.sha256
        ).hexdigest()
        return signature
    
    def verify_signature(self, message: str, signature: str) -> bool:
        """Xác minh chữ ký
        
        Args:
            message: Thông điệp
            signature: Chữ ký
            
        Returns:
            True nếu chữ ký đúng (do wallet người đó ký)
        """
        expected_sig = self.sign_message(message)
        return signature == expected_sig
    
    def __repr__(self) -> str:
        return f"Wallet(Address: {self.address}, Public: {self.public_key})"


# Test
if __name__ == "__main__":
    print("=== Testing Crypto Utils ===\n")
    
    # Test 1: SHA256
    print("1. SHA256 Test:")
    data = b"hello world"
    hash1 = CryptoUtil.sha256(data)
    print(f"   SHA256('hello world') = {hash1}")
    print()
    
    # Test 2: Leading zeros
    print("2. Leading Zeros Test:")
    hash2 = CryptoUtil.sha256(b"test")
    zeros = CryptoUtil.count_leading_zeros(hash2)
    print(f"   Hash: {hash2}")
    print(f"   Leading zeros: {zeros}")
    print()
    
    # Test 3: Merkle Root
    print("3. Merkle Root Test:")
    transactions = [
        {"id": 1, "from": "A", "to": "B", "amount": 10},
        {"id": 2, "from": "C", "to": "D", "amount": 20},
        {"id": 3, "from": "E", "to": "F", "amount": 30},
        {"id": 4, "from": "G", "to": "H", "amount": 40},
    ]
    merkle = CryptoUtil.merkle_root(transactions)
    print(f"   Transactions: {len(transactions)}")
    print(f"   Merkle Root: {merkle}")
    print()
    
    # Test 4: Wallet
    print("4. Wallet Test:")
    wallet = SimpleWallet()
    print(f"   {wallet}")
    print(f"   Private Key: {wallet.private_key}")
    
    # Sign message
    message = "Transfer 10 coins to Alice"
    signature = wallet.sign_message(message)
    print(f"   Message: {message}")
    print(f"   Signature: {signature}")
    
    # Verify
    is_valid = wallet.verify_signature(message, signature)
    print(f"   Verification: {is_valid}")
    print()
    
    # Test 5: PoW Check
    print("5. PoW Check Test:")
    difficulty = 2
    test_hash = CryptoUtil.sha256(b"test")
    is_pow = CryptoUtil.check_pow(test_hash, difficulty)
    print(f"   Hash: {test_hash}")
    print(f"   Difficulty: {difficulty}")
    print(f"   Valid PoW: {is_pow}")
