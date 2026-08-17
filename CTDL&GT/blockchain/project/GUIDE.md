# SimpleChain - Hệ Thống Blockchain Giáo Dục

## 📚 Tài Liệu

Đọc các file tài liệu chi tiết:

### Kiến Trúc & Thiết Kế

1. [ARCHITECTURE.md](docs/ARCHITECTURE.md) - Kiến trúc tổng thể hệ thống
   - Luồng hoạt động
   - Cấu trúc block & transaction
   - Sơ đồ liên kết block
   - Merkle Tree
   - State management

2. [DESIGN.md](docs/DESIGN.md) - Thiết kế chi tiết
   - Cấu trúc Block (header, body)
   - Cấu trúc Transaction
   - Hash Function (SHA-256)
   - Digital Signature (ECDSA)
   - Merkle Root & Proof
   - Smart Contracts (basic)
   - Networking & Propagation
   - Light Client

3. [SECURITY.md](docs/SECURITY.md) - Bảo mật & Đồng Thuận
   - Mã hóa & Hash (SHA256, ECDSA)
   - Proof of Work (PoW)
   - Blockchain Security
   - Attack Vectors (51%, Double-spend, Sybil, Eclipse)
   - So sánh Consensus (PoW, PoS, DPoS, PBFT)
   - Transaction Malleability
   - Smart Contract Vulnerabilities

## 🚀 Hướng Dẫn Chạy

### 1. Chuẩn bị môi trường

```bash
# Cd vào thư mục project
cd project

# Tạo virtual environment (nếu cần)
python -m venv venv
venv\Scripts\activate  # Windows
# hoặc: source venv/bin/activate  # Linux/Mac

# Cài dependencies
pip install -r requirements.txt
```

### 2. Chạy Demo Cơ Bản

```bash
cd examples
python basic_demo.py
```

Output sẽ hiển thị:

- Tạo blockchain
- Tạo accounts
- Submit transactions
- Mining blocks
- Xác thực chain
- Trạng thái tài khoản cuối cùng

### 3. Chạy Demo Network

```bash
python network_demo.py
```

Output sẽ hiển thị:

- Tạo 3 nodes
- Connect nodes (P2P)
- Broadcast transactions
- Mining trên các nodes khác nhau
- Synchronization
- Chain validation

### 4. Test Tự Động

```bash
cd ../tests
pytest test_blockchain.py -v
pytest test_transaction.py -v
pytest test_block.py -v
```

## 📦 Cấu Trúc Code

```
src/
├── crypto.py          # Mã hóa: SHA256, ECDSA, Merkle Tree
├── transaction.py     # Transaction & Mempool
├── block.py           # Block & Genesis Block
├── blockchain.py      # Blockchain chính, Account, Consensus
└── __init__.py        # Package initialization

examples/
├── basic_demo.py      # Demo blockchain đơn giản
├── network_demo.py    # Demo mạng P2P multi-node
└── smart_contract.py  # (Sắp tới)

tests/
├── test_crypto.py
├── test_transaction.py
├── test_block.py
└── test_blockchain.py

docs/
├── ARCHITECTURE.md    # Kiến trúc
├── DESIGN.md          # Thiết kế
└── SECURITY.md        # Bảo mật
```

## 🔑 Tính Năng Chính

### ✅ Đã Triển Khai

- [x] SHA-256 Hashing
- [x] Digital Signature (HMAC simplified)
- [x] Merkle Tree & Merkle Root
- [x] Block Structure (header + transactions)
- [x] Transaction Pool (Mempool)
- [x] Proof of Work (PoW)
- [x] Blockchain main chain
- [x] Transaction validation
- [x] Account state management
- [x] Chain synchronization
- [x] P2P node communication
- [x] Genesis block
- [x] Mining with reward
- [x] Chain validation

### 🚧 Sắp Tới

- [ ] ECDSA (secp256k1) thực sự
- [ ] Smart Contracts execution
- [ ] Advanced consensus (PoS, PBFT)
- [ ] Layer 2 solutions
- [ ] Sharding
- [ ] Persistent storage (RocksDB, LevelDB)
- [ ] Web API
- [ ] Dashboard/UI

## 📝 Ví Dụ Code

### Tạo Blockchain

```python
from src.blockchain import Blockchain

# Tạo blockchain
bc = Blockchain(difficulty=2, mining_reward=10)

# Lấy genesis block
genesis = bc.get_latest_block()
print(f"Genesis: {genesis}")
```

### Tạo Account & Transfer

```python
# Tạo accounts
alice = "0xAlice"
bob = "0xBob"

bc.get_account(alice).balance = 100
bc.get_account(bob).balance = 50

# Tạo transaction
from src.transaction import Transaction

tx = Transaction(alice, bob, 10, 0.1)
bc.submit_transaction(tx)

# Mine block
miner = "0xMiner"
bc.mine_block(miner)

# Check balance
print(f"Alice balance: {bc.get_balance(alice)}")
print(f"Bob balance: {bc.get_balance(bob)}")
```

### Multi-Node Network

```python
from examples.network_demo import Node
from src.transaction import Transaction

# Tạo nodes
node_a = Node("NodeA")
node_b = Node("NodeB")

# Connect
node_a.connect_to(node_b)
node_b.connect_to(node_a)

# Transactions
tx = Transaction("0xAlice", "0xBob", 50, 1)
node_a.broadcast_transaction(tx)

# Mining
block = node_a.mine_block("0xMiner")
node_a.broadcast_block(block)
```

## 🎓 Điểm Chính Học Được

### Khái Niệm Blockchain

- Cấu trúc dữ liệu: Block, Transaction, Merkle Tree
- Mạng lưới: P2P communication, Broadcast, Sync
- Đồng thuận: Proof of Work
- Bảo mật: Hashing, Digital Signature, PoW
- State: Account model, Ledger

### Lập Trình

- Data structures: Linked list (blockchain)
- Cryptography: SHA256, HMAC
- Networking: P2P, Broadcasting
- State management: Accounting, Validation
- Object-oriented: Classes, inheritance

### Hệ Thống Phân Tán

- Consensus mechanisms
- Network topology
- Node synchronization
- Byzantine fault tolerance

## ⚙️ Thực Hiện Chi Tiết

### PoW Algorithm

```
Input: Block data, Difficulty
Output: Nonce

1. nonce = 0
2. hash = SHA256(block_data + nonce)
3. if hash < target:
     return nonce
4. nonce++
5. goto 2
```

### Merkle Root Calculation

```
TXs: [TX1, TX2, TX3, TX4]

Level 0: H1, H2, H3, H4
Level 1: H(H1+H2), H(H3+H4)
Level 2: H(H(H1+H2) + H(H3+H4)) = Merkle Root
```

### State Update

```
For each transaction TX in block:
  sender.balance -= TX.amount + TX.fee
  receiver.balance += TX.amount
  miner.balance += sum(TX.fee) + block_reward
```

## 🔗 Liên Kết Hữu Ích

- Bitcoin Whitepaper: https://bitcoin.org/en/developer-reference
- Ethereum Yellowpaper: https://ethereum.org/
- Merkle Trees: https://en.wikipedia.org/wiki/Merkle_tree
- ECDSA: https://en.wikipedia.org/wiki/Elliptic_Curve_Digital_Signature_Algorithm
- PoW: https://en.wikipedia.org/wiki/Proof_of_work

## 📖 Tài Liệu Đọc Thêm

### Books

- "Mastering Bitcoin" - Andreas Roennow
- "Cryptography and Network Security" - William Stallings
- "The Bitcoin Standard" - Saifedean Ammous

### Papers

- Bitcoin: A Peer-to-Peer Electronic Cash System (Satoshi Nakamoto)
- Practical Byzantine Fault Tolerance (Miguel Castro, Barbara Liskov)
- Proof of Stake (Vitalik Buterin)

## 🤝 Contribute

Các đề xuất cải tiến:

1. Fork repository
2. Tạo feature branch
3. Commit changes
4. Push branch
5. Create Pull Request

## 📄 License

Giáo dục - Tự do sử dụng

## 👨‍💻 Tác Giả

AI Blockchain Expert - 2026

---

**Happy Blockchain Learning! 🚀**
