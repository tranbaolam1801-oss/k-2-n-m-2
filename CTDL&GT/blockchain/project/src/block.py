"""
Mô-đun Block
Định nghĩa cấu trúc Block
"""

from dataclasses import dataclass, field
from datetime import datetime
from typing import List, Optional
from crypto import CryptoUtil
from transaction import Transaction


@dataclass
class BlockHeader:
    """Block Header - chứa metadata của block
    
    Attributes:
        version: Phiên bản protocol
        previous_hash: Hash của block trước
        merkle_root: Merkle root của transactions
        timestamp: Khi tạo block
        difficulty: Độ khó mining
        nonce: Number used once để PoW
    """
    
    version: int = 1
    previous_hash: str = "0" * 64
    merkle_root: str = "0" * 64
    timestamp: Optional[int] = None
    difficulty: int = 4
    nonce: int = 0
    
    def __post_init__(self):
        if self.timestamp is None:
            self.timestamp = int(datetime.now().timestamp())


@dataclass
class Block:
    """Một block trong blockchain
    
    Attributes:
        index: Vị trí block trong chain (từ 0)
        header: Block header
        transactions: Danh sách transactions
        hash: Hash của block
    """
    
    index: int
    header: BlockHeader = field(default_factory=BlockHeader)
    transactions: List[Transaction] = field(default_factory=list)
    hash: Optional[str] = field(init=False, default=None)
    
    def __post_init__(self):
        """Khởi tạo sau khi __init__"""
        if not self.hash:
            self.hash = self.calculate_hash()
    
    def to_dict(self, include_hash: bool = True) -> dict:
        """Chuyển block thành dictionary
        
        Args:
            include_hash: Có bao gồm hash không?
            
        Returns:
            Dictionary của block
        """
        d = {
            'index': self.index,
            'version': self.header.version,
            'previous_hash': self.header.previous_hash,
            'merkle_root': self.header.merkle_root,
            'timestamp': self.header.timestamp,
            'difficulty': self.header.difficulty,
            'nonce': self.header.nonce,
            'transaction_count': len(self.transactions),
            'transactions': [
                tx.to_dict(include_id=False) for tx in self.transactions
            ]
        }
        
        if include_hash:
            d['hash'] = self.hash
        
        return d
    
    def calculate_hash(self) -> str:
        """Tính hash của block
        
        Returns:
            Hex string của hash
        """
        # Tính merkle root nếu chưa có
        if self.header.merkle_root == "0" * 64 and len(self.transactions) > 0:
            self.header.merkle_root = self.calculate_merkle_root()
        
        # Hash của header (bao gồm nonce)
        header_dict = {
            'version': self.header.version,
            'previous_hash': self.header.previous_hash,
            'merkle_root': self.header.merkle_root,
            'timestamp': self.header.timestamp,
            'difficulty': self.header.difficulty,
            'nonce': self.header.nonce,
        }
        
        return CryptoUtil.hash_object(header_dict)
    
    def calculate_merkle_root(self) -> str:
        """Tính Merkle Root từ transactions
        
        Returns:
            Hex string của merkle root
        """
        if not self.transactions:
            return CryptoUtil.sha256(b'empty')
        
        return CryptoUtil.merkle_root(self.transactions)
    
    def update_merkle_root(self):
        """Update merkle root (khi transactions thay đổi)"""
        self.header.merkle_root = self.calculate_merkle_root()
        self.hash = self.calculate_hash()
    
    def add_transaction(self, tx: Transaction) -> bool:
        """Thêm transaction vào block
        
        Args:
            tx: Transaction
            
        Returns:
            True nếu thêm thành công
        """
        if tx is None:
            return False
        
        self.transactions.append(tx)
        return True
    
    def add_transactions(self, transactions: List[Transaction]) -> int:
        """Thêm nhiều transactions
        
        Args:
            transactions: Danh sách transactions
            
        Returns:
            Số lượng transactions đã thêm
        """
        count = 0
        for tx in transactions:
            if self.add_transaction(tx):
                count += 1
        return count
    
    def get_transaction_count(self) -> int:
        """Số lượng transactions trong block"""
        return len(self.transactions)
    
    def get_size(self) -> int:
        """Kích thước block (bytes) - approximate"""
        header_size = 80  # Simplified
        tx_size = sum(
            len(tx.sender) + len(tx.receiver) + 50
            for tx in self.transactions
        )
        return header_size + tx_size
    
    def mine(self, target_difficulty: Optional[int] = None) -> None:
        """Mine block (tìm valid nonce)
        
        Args:
            target_difficulty: Độ khó (số leading zeros)
        """
        if target_difficulty is None:
            target_difficulty = self.header.difficulty
        
        # Update merkle root trước
        self.update_merkle_root()
        
        print(f"⛏️ Mining block {self.index} (difficulty={target_difficulty})...")
        
        nonce = 0
        while True:
            self.header.nonce = nonce
            self.hash = self.calculate_hash()
            
            # Check PoW
            leading_zeros = CryptoUtil.count_leading_zeros(self.hash)
            
            if leading_zeros >= target_difficulty:
                print(f"✅ Block mined! Nonce={nonce}")
                print(f"   Hash: {self.hash[:32]}...")
                return
            
            if nonce % 100000 == 0 and nonce > 0:
                print(f"   Trying nonce {nonce}...")
            
            nonce += 1
    
    def verify_pow(self, difficulty: Optional[int] = None) -> bool:
        """Kiểm tra xem block có hợp lệ PoW không
        
        Args:
            difficulty: Độ khó cần check
            
        Returns:
            True nếu PoW hợp lệ
        """
        if difficulty is None:
            difficulty = self.header.difficulty
        
        leading_zeros = CryptoUtil.count_leading_zeros(self.hash)
        return leading_zeros >= difficulty
    
    def verify(self, previous_block: Optional['Block'] = None) -> bool:
        """Xác minh block hợp lệ
        
        Args:
            previous_block: Block trước (để check link)
            
        Returns:
            True nếu block hợp lệ
        """
        # 1. Check PoW
        if not self.verify_pow():
            print(f"❌ Error: PoW là không hợp lệ")
            return False
        
        # 2. Check hash
        calculated_hash = self.calculate_hash()
        if calculated_hash != self.hash:
            print(f"❌ Error: Hash không match")
            return False
        
        # 3. Check merkle root
        merkle = self.calculate_merkle_root()
        if merkle != self.header.merkle_root:
            print(f"❌ Error: Merkle root không match")
            return False
        
        # 4. Check link to previous block
        if previous_block is not None:
            if self.header.previous_hash != previous_block.hash:
                print(f"❌ Error: Previous hash không match")
                return False
            
            if self.header.timestamp <= previous_block.header.timestamp:
                print(f"❌ Error: Timestamp không tăng")
                return False
        
        return True
    
    def __repr__(self) -> str:
        return (f"Block(index={self.index}, txs={len(self.transactions)}, "
                f"hash={self.hash[:16]}...)")


class GenesisBlock(Block):
    """Genesis Block - Block đầu tiên của blockchain"""
    
    def __init__(self):
        """Khởi tạo genesis block"""
        super().__init__(
            index=0,
            header=BlockHeader(
                previous_hash="0" * 64,
                timestamp=int(datetime.now().timestamp()),
                difficulty=2,
                nonce=0
            ),
            transactions=[]
        )
        # Genesis block không cần mine
        self.hash = self.calculate_hash()
    
    def __repr__(self) -> str:
        return f"GenesisBlock(hash={self.hash[:16]}...)"
                print(f"Error: Timestamp không tăng")
                return False
            
            if self.index != previous_block.index + 1:
                print(f"Error: Index không liên tiếp")
                return False
        
        # 5. Check transactions
        for tx in self.transactions:
            # Có thể verify transaction ở đây
            pass
        
        return True
    
    def __repr__(self) -> str:
        return (f"Block#{self.index}(tx={self.get_transaction_count()}, "
                f"difficulty={self.header.difficulty}, "
                f"hash={self.hash[:16] if self.hash else 'None'}...)")


class GenesisBlock(Block):
    """Genesis Block - block đầu tiên trong chain"""
    
    def __init__(self):
        super().__init__(
            index=0,
            header=BlockHeader(
                version=1,
                previous_hash="0" * 64,
                timestamp=int(datetime.now().timestamp()),
                difficulty=2
            ),
            transactions=[]
        )
        
        # Mine genesis block
        self.mine(target_difficulty=1)  # Easy để nhanh


# Test
if __name__ == "__main__":
    print("=== Testing Block ===\n")
    
    # Test 1: Create block
    print("1. Create Block:")
    block = Block(
        index=0,
        header=BlockHeader(
            difficulty=2
        )
    )
    print(f"   {block}")
    print()
    
    # Test 2: Add transactions
    print("2. Add Transactions:")
    tx1 = Transaction("Alice", "Bob", 10, 0.1)
    tx2 = Transaction("Bob", "Charlie", 5, 0.05)
    
    block.add_transactions([tx1, tx2])
    print(f"   Added {block.get_transaction_count()} transactions")
    print(f"   Block size: {block.get_size()} bytes")
    print()
    
    # Test 3: Mine block
    print("3. Mine Block:")
    block.mine()
    print(f"   PoW Valid: {block.verify_pow()}")
    print(f"   Hash: {block.hash}")
    print()
    
    # Test 4: Verify block
    print("4. Verify Block:")
    is_valid = block.verify()
    print(f"   Block valid: {is_valid}")
    print()
    
    # Test 5: Genesis block
    print("5. Genesis Block:")
    genesis = GenesisBlock()
    print(f"   {genesis}")
    print(f"   Valid: {genesis.verify()}")
    print()
    
    # Test 6: Block chain
    print("6. Block Chain Link:")
    block2 = Block(
        index=1,
        header=BlockHeader(
            previous_hash=genesis.hash,
            difficulty=2
        )
    )
    block2.add_transaction(Transaction("Charlie", "Alice", 3, 0.01))
    block2.mine()
    
    print(f"   Genesis: {genesis}")
    print(f"   Block2: {block2}")
    print(f"   Block2 valid: {block2.verify(previous_block=genesis)}")
