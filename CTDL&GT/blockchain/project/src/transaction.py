"""
Mô-đun Transaction
Định nghĩa cấu trúc Transaction
"""

from dataclasses import dataclass, field
from datetime import datetime
from typing import Optional, List, Dict
import json
from crypto import CryptoUtil, SimpleWallet


@dataclass
class Transaction:
    """Một transaction trong blockchain
    
    Attributes:
        sender: Địa chỉ người gửi
        receiver: Địa chỉ người nhận
        amount: Số lượng gửi
        fee: Phí giao dịch
        timestamp: Khi tạo transaction
        nonce: Số thứ tự (chống replay)
        signature: Chữ ký số
        tx_id: ID của transaction (hash)
    """
    
    sender: str
    receiver: str
    amount: float
    fee: float = 0.0
    timestamp: Optional[int] = None
    nonce: int = 0
    signature: Optional[str] = None
    tx_id: Optional[str] = field(init=False, default=None)
    
    def __post_init__(self):
        """Khởi tạo sau khi __init__"""
        if self.timestamp is None:
            self.timestamp = int(datetime.now().timestamp())
        if self.tx_id is None:
            self.tx_id = self.calculate_hash()
    
    def to_dict(self, include_signature: bool = True, include_id: bool = True) -> dict:
        """Chuyển transaction thành dictionary
        
        Args:
            include_signature: Có bao gồm chữ ký không?
            include_id: Có bao gồm tx_id không?
            
        Returns:
            Dictionary của transaction
        """
        d = {
            'sender': self.sender,
            'receiver': self.receiver,
            'amount': self.amount,
            'fee': self.fee,
            'timestamp': self.timestamp,
            'nonce': self.nonce,
        }
        
        if include_signature and self.signature:
            d['signature'] = self.signature
        
        if include_id and self.tx_id:
            d['tx_id'] = self.tx_id
        
        return d
    
    def calculate_hash(self) -> str:
        """Tính hash của transaction
        
        Note: Hash không bao gồm signature (pre-sign hash)
        
        Returns:
            Hex string của TX ID
        """
        tx_dict = {
            'sender': self.sender,
            'receiver': self.receiver,
            'amount': self.amount,
            'fee': self.fee,
            'timestamp': self.timestamp,
            'nonce': self.nonce,
        }
        return CryptoUtil.hash_object(tx_dict)
    
    def __repr__(self) -> str:
        return (f"TX({self.sender[:8]}→{self.receiver[:8]}, "
                f"{self.amount}+{self.fee}fee)")


class TransactionPool:
    """Transaction Mempool - Lưu trữ pending transactions"""
    
    def __init__(self):
        """Khởi tạo pool rỗng"""
        self.pending_transactions: Dict[str, Transaction] = {}
        self.sender_nonce: Dict[str, int] = {}
    
    def add_transaction(self, tx: Transaction, validate: bool = True) -> bool:
        """Thêm transaction vào pool
        
        Args:
            tx: Transaction để thêm
            validate: Có validate trước không?
            
        Returns:
            True nếu thêm thành công
        """
        if validate:
            if not self.validate_transaction(tx):
                return False
        
        # Check duplicate
        if tx.tx_id in self.pending_transactions:
            print(f"ERROR: TX {tx.tx_id[:8]}... duplicate!")
            return False
        
        # Thêm vào pool
        self.pending_transactions[tx.tx_id] = tx
        
        # Update nonce
        if tx.sender not in self.sender_nonce:
            self.sender_nonce[tx.sender] = 0
        self.sender_nonce[tx.sender] += 1
        
        return True
    
    def validate_transaction(self, tx: Transaction) -> bool:
        """Kiểm tra transaction hợp lệ"""
        if tx.sender == tx.receiver:
            return False
        
        if tx.amount <= 0 or tx.fee < 0:
            return False
        
        return True
    
    def get_transactions(self, count: Optional[int] = None) -> List[Transaction]:
        """Lấy transactions từ pool (ordered by fee descending)
        
        Args:
            count: Số lượng transactions lấy (None = tất cả)
            
        Returns:
            Danh sách transactions (sorted by fee descending)
        """
        # Sort by fee descending
        sorted_txs = sorted(
            self.pending_transactions.values(),
            key=lambda x: x.fee,
            reverse=True
        )
        
        if count is None:
            return sorted_txs
        else:
            return sorted_txs[:count]
    
    def remove_transaction(self, tx_id: str) -> bool:
        """Xóa transaction khỏi pool (sau khi confirmed)
        
        Args:
            tx_id: ID của transaction
            
        Returns:
            True nếu xóa thành công
        """
        if tx_id in self.pending_transactions:
            del self.pending_transactions[tx_id]
            return True
        return False
    
    def remove_transactions(self, tx_ids: list) -> int:
        """Xóa nhiều transactions
        
        Args:
            tx_ids: Danh sách TX IDs
            
        Returns:
            Số lượng transactions đã xóa
        """
        count = 0
        for tx_id in tx_ids:
            if self.remove_transaction(tx_id):
                count += 1
        return count
    
    def clear(self):
        """Xóa tất cả pending transactions"""
        self.pending_transactions.clear()
        self.sender_nonce.clear()
    
    def size(self) -> int:
        """Số lượng pending transactions"""
        return len(self.pending_transactions)
    
    def __repr__(self) -> str:
        return f"TransactionPool({self.size()} pending)"


# Test
if __name__ == "__main__":
    print("=== Testing Transaction ===\n")
    
    # Test 1: Create transaction
    print("1. Create Transaction:")
    tx = Transaction(
        sender="0xAlice",
        receiver="0xBob",
        amount=10.5,
        fee=0.1
    )
    print(f"   {tx}")
    print(f"   TX ID: {tx.tx_id}")
    print()
    
    # Test 2: Sign transaction
    print("2. Sign Transaction:")
    wallet = SimpleWallet()
    print(f"   Wallet Address: {wallet.address}")
    
    tx2 = Transaction(
        sender=wallet.address,
        receiver="0xBob",
        amount=5.0,
        fee=0.05
    )
    print(f"   Before sign - TX ID: {tx2.tx_id}")
    
    tx2.sign(wallet)
    print(f"   After sign - TX ID: {tx2.tx_id}")
    print(f"   Signature: {tx2.signature[:20]}...")
    print()
    
    # Test 3: Transaction Pool
    print("3. Transaction Pool:")
    pool = TransactionPool()
    
    # Thêm transactions
    for i in range(3):
        tx_temp = Transaction(
            sender=f"0xSender{i}",
            receiver=f"0xReceiver{i}",
            amount=float(i + 1),
            fee=float(0.1 * (i + 1))
        )
        success = pool.add_transaction(tx_temp, validate=False)
        print(f"   Add TX{i}: {success}")
    
    print(f"   Pool size: {pool.size()}")
    print()
    
    # Test 4: Get top transactions
    print("4. Get Top Transactions (by fee):")
    top_txs = pool.get_transactions(count=2)
    for tx_temp in top_txs:
        print(f"   {tx_temp}")
