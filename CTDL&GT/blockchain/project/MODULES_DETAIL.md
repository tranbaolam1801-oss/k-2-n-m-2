# 📊 SimpleChain - Tóm Tắt Chi Tiết Từng Mô-đun

## 🔷 Module 1: crypto.py - Tiền tố Mã Hóa

### Mục đích

- Cung cấp các hàm mã hóa cơ bản
- Hashing, signature, merkle tree
- Wallet generation

### Các Class & Function

#### CryptoUtil - Tiêu ích mã hóa

```python
class CryptoUtil:
    @staticmethod
    def sha256(data: bytes) -> str:
        """SHA256 hash"""

    @staticmethod
    def double_sha256(data: bytes) -> str:
        """SHA256(SHA256(data))"""

    @staticmethod
    def hash_object(obj: dict) -> str:
        """Hash Python dictionary"""

    @staticmethod
    def merkle_root(transactions: list) -> str:
        """Tính Merkle Root"""

    @staticmethod
    def count_leading_zeros(hash_hex: str) -> int:
        """Đếm bit 0 ở đầu"""

    @staticmethod
    def check_pow(hash_value: str, difficulty: int) -> bool:
        """Kiểm tra PoW"""
```

#### SimpleWallet - Wallet đơn giản

```python
class SimpleWallet:
    def __init__(self, private_key: str = None):
        """Tạo wallet"""
        self.private_key      # Private key (secret)
        self.public_key       # Public key (derived)
        self.address          # Address (derived from public)

    def sign_message(self, message: str) -> str:
        """Ký message"""

    def verify_signature(self, message: str, signature: str) -> bool:
        """Xác minh chữ ký"""
```

### Ứng Dụng

- Hash blocks, transactions
- Build Merkle tree
- Create & sign wallets
- Verify PoW

### Ví Dụ

```python
from crypto import CryptoUtil, SimpleWallet

# Hash
hash_val = CryptoUtil.sha256(b"hello")

# Wallet
wallet = SimpleWallet()
sig = wallet.sign_message("Transfer 10 coins")
```

---

## 🔷 Module 2: transaction.py - Transactions

### Mục đích

- Định nghĩa Transaction structure
- Manage Mempool
- Validate transactions

### Các Class

#### Transaction - Một giao dịch

```python
@dataclass
class Transaction:
    sender: str              # Người gửi
    receiver: str            # Người nhận
    amount: float            # Số tiền
    fee: float = 0.0         # Phí
    timestamp: int = None
    nonce: int = 0           # Replay protection
    signature: str = None
    tx_id: str               # Computed hash

    def calculate_hash(self) -> str:
        """Hash của transaction (không bao gồm signature)"""

    def sign(self, wallet: SimpleWallet) -> None:
        """Ký transaction"""

    def verify_signature(self, public_key: str) -> bool:
        """Xác minh chữ ký"""
```

#### TransactionPool - Mempool

```python
class TransactionPool:
    def __init__(self):
        self.pending_transactions: Dict[str, Transaction]
        self.sender_nonce: Dict[str, int]

    def add_transaction(self, tx: Transaction, validate=True) -> bool:
        """Thêm TX vào pool"""

    def validate_transaction(self, tx: Transaction) -> bool:
        """Validate TX"""

    def get_transactions(self, count: int = None) -> list:
        """Lấy TXs (sorted by fee)"""

    def remove_transaction(self, tx_id: str) -> bool:
        """Xóa TX sau khi confirmed"""
```

### Flow

```
User creates TX
  ↓
Submit to Mempool
  ↓
Validator checks:
  - Syntax
  - Signature
  - Balance
  - Nonce
  ↓
Add to Mempool if valid
  ↓
Miner picks TXs from pool
  ↓
Include in new block
  ↓
Mine & broadcast
  ↓
TX confirmed (added to chain)
  ↓
Remove from mempool
```

### Ví Dụ

```python
from transaction import Transaction, TransactionPool

# Tạo TX
tx = Transaction("AliceAddr", "BobAddr", 50, 0.1)

# Tạo pool
pool = TransactionPool()

# Thêm vào
pool.add_transaction(tx)

# Lấy top TXs
top = pool.get_transactions(count=10)
```

---

## 🔷 Module 3: block.py - Blocks

### Mục đích

- Định nghĩa Block structure
- Manage block header
- Mining & validation

### Các Class

#### BlockHeader - Block Header

```python
@dataclass
class BlockHeader:
    version: int = 1
    previous_hash: str = "0"*64    # Link to previous
    merkle_root: str = "0"*64      # Hash of TXs
    timestamp: int = None
    difficulty: int = 4             # PoW difficulty
    nonce: int = 0                  # For PoW

    def __post_init__(self):
        if timestamp is None: set current time
```

#### Block - Một block

```python
@dataclass
class Block:
    index: int
    header: BlockHeader
    transactions: List[Transaction]
    hash: str                        # Computed

    def calculate_hash(self) -> str:
        """Hash của block (bao gồm nonce)"""

    def calculate_merkle_root(self) -> str:
        """Compute merkle root từ TXs"""

    def mine(self, target_difficulty: int = None) -> None:
        """Mine block (find valid nonce)"""

    def verify_pow(self, difficulty: int = None) -> bool:
        """Check PoW valid?"""

    def verify(self, previous_block: Block = None) -> bool:
        """Verify đầy đủ block"""

    def add_transaction(self, tx: Transaction) -> bool:
        """Thêm TX vào block"""
```

#### GenesisBlock - Block đầu tiên

```python
class GenesisBlock(Block):
    """First block, special"""
    def __init__(self):
        # Create with special properties
        # previous_hash = all zeros
        # Mine immediately
```

### Flow Mining

```
1. Collect TXs from mempool
2. Create block with TXs
3. Loop:
   - nonce += 1
   - hash = SHA256(block_data + nonce)
   - if hash < target:
       Return block (mined!)
4. Broadcast to peers
5. Peers verify & add
```

### Ví Dụ

```python
from block import Block, BlockHeader
from transaction import Transaction

# Tạo block
block = Block(
    index=1,
    header=BlockHeader(difficulty=2)
)

# Thêm TX
tx = Transaction("A", "B", 10, 0.1)
block.add_transaction(tx)

# Mine
block.mine()

# Verify
is_valid = block.verify()
```

---

## 🔷 Module 4: blockchain.py - Blockchain Chính

### Mục đích

- Manage blockchain main chain
- Account state management
- Consensus & mining
- Chain validation

### Các Class

#### Account - Tài khoản

```python
class Account:
    address: str           # Địa chỉ
    balance: float         # Số tiền hiện tại
    nonce: int             # Số TXs (replay protection)
```

#### Blockchain - Blockchain chính

```python
class Blockchain:
    def __init__(self, difficulty: int = 2, mining_reward: float = 10):
        self.chain: List[Block]              # Linked blocks
        self.difficulty: int
        self.mining_reward: float
        self.accounts: Dict[str, Account]    # State
        self.transaction_pool: TransactionPool

    def add_block(self, block: Block) -> bool:
        """Thêm block vào chain"""

    def mine_block(self, miner_address: str) -> Block:
        """Mine block mới"""

    def submit_transaction(self, tx: Transaction) -> bool:
        """Submit TX"""

    def get_account(self, address: str) -> Account:
        """Lấy account"""

    def get_balance(self, address: str) -> float:
        """Get balance"""

    def is_valid_chain(self) -> bool:
        """Validate toàn bộ chain"""

    def get_chain_info(self) -> dict:
        """Chain statistics"""
```

### State Management

```
Initial:
  Alice: 1000
  Bob: 500

TX1: Alice → Bob: 100 (fee: 1)
  Alice: 1000 - 100 - 1 = 899
  Bob: 500 + 100 = 600

TX2: Bob → Alice: 50 (fee: 0.5)
  Alice: 899 + 50 = 949
  Bob: 600 - 50 - 0.5 = 549.5

Block mined by Miner: reward = 10
  Miner: 0 + 10 + fees(1 + 0.5) = 11.5
```

### Consensus Flow

```
1. Collect pending TXs
2. Create block
3. PoW:
   try nonce until valid
4. Add block:
   - Validate
   - Process TXs → Update state
   - Adjust difficulty
5. Broadcast
6. Other nodes:
   - Validate
   - Add to chain
   - Update state
```

### Ví Dụ

```python
from blockchain import Blockchain
from transaction import Transaction

# Tạo BC
bc = Blockchain(difficulty=2, mining_reward=10)

# Setup accounts
bc.get_account("0xAlice").balance = 1000
bc.get_account("0xBob").balance = 500

# Create & submit TX
tx = Transaction("0xAlice", "0xBob", 100, 1)
bc.submit_transaction(tx)

# Mine
miner = "0xMiner"
block = bc.mine_block(miner)

# Check
print(bc.get_balance("0xAlice"))  # 899
print(bc.get_balance("0xBob"))    # 600
```

---

## 🏗️ Kiến Trúc Module

```
┌─────────────────────────────────────┐
│        Blockchain (Main)            │
│  - Main chain management            │
│  - State management                 │
│  - Mining & consensus               │
└─────────────────────────────────────┘
         ▲              ▲
         │              │
    ┌────┴──────┐  ┌────┴──────┐
    │   Block   │  │ TXPool    │
    │  - Header │  │ - Pending │
    │  - Mining │  │ - Validate│
    └─────┬─────┘  └─────┬─────┘
          │              │
    ┌─────┴──────────────┼──────┐
    │                    │      │
┌───┴─────────┐  ┌──────▼───┐  │
│Transaction  │  │  Crypto  │  │
│ - Sign      │  │ - Hash   │  │
│ - Verify    │  │ - Merkle │  │
└─────────────┘  └──────────┘  │
                               │
                         ┌─────▼────┐
                         │  Wallet  │
                         │- KeyPair │
                         └──────────┘
```

---

## 🔄 Luồng Hoạt Động Toàn Bộ Hệ Thống

### Scenario: Alice gửi Bob 10 coins

```
1. ALICE tạo Transaction
   TX = Transaction(Alice_addr, Bob_addr, 10, 0.1)

2. ALICE ký
   TX.sign(alice_wallet)
   → Tính hash TX
   → Ký với private key
   → Tính TX ID

3. ALICE gửi TX
   blockchain.submit_transaction(TX)
   → Validate: Đủ balance? Có chữ ký?
   → Thêm vào Mempool

4. MINER lấy TX
   pending_txs = pool.get_transactions(count=10)
   → Lấy top TXs by fee

5. MINER tạo Block
   block = Block(index=N, txs=[coinbase + pending])
   → Tính merkle root
   → Tính header

6. MINER mine
   block.mine()
   → Tìm nonce sao cho PoW valid
   → hash = SHA256(block + nonce) < target

7. MINER broadcast
   blockchain.add_block(block)
   → Validate block
   → Process TXs:
     - Alice: 1000 - 10 - 0.1 = 989.9
     - Bob: 500 + 10 = 510
     - Miner: 10 + 0.1 = 10.1
   → Add to chain
   → Broadcast to peers

8. PEERS nhận block
   peer.add_block(block)
   → Validate
   → Update state
   → Sync mempool (remove confirmed TXs)

9. RESULT
   - Block added to chain
   - State updated on all nodes
   - TX confirmed (1 confirmation)
   - Wait 6 confirmations for finality
```

---

## 📊 Data Structures

### Linked List (Blockchain)

```
Genesis → Block1 → Block2 → Block3 → ...
 hash0     hash1    hash2    hash3
 prev=0    prev=0   prev=1   prev=2
           ↑        ↑        ↑
           └────────┴────────┘
           Linked by previous_hash
```

### Merkle Tree (Block)

```
                Merkle Root
                     │
          ┌──────────┴──────────┐
          │                     │
       Node01                Node23
       /      \             /      \
      H0      H1          H2       H3
      │       │           │        │
     TX0     TX1         TX2      TX3
```

### Account State

```
Blockchain:
└── accounts: Dict[address → Account]
    ├── Account(0xAlice)
    │   ├── balance: 989.9
    │   └── nonce: 1
    ├── Account(0xBob)
    │   ├── balance: 510
    │   └── nonce: 0
    └── Account(0xMiner)
        ├── balance: 10.1
        └── nonce: 0
```

---

## ✅ Checklist Hiểu Biết

Sau khi học hết, bạn sẽ hiểu:

- [x] Cấu trúc Block, Transaction
- [x] Proof of Work vận hành
- [x] Merkle Tree & Root
- [x] Hash functions applications
- [x] Digital signatures
- [x] State management (Account model)
- [x] Transaction validation
- [x] Block validation
- [x] Chain validation
- [x] Mining process
- [x] P2P communication
- [x] Mempool management
- [x] Network synchronization
- [x] Security: attacks & defenses
- [x] Consensus mechanisms

---

**Master SimpleChain → Understand Real Blockchains! 🚀**
