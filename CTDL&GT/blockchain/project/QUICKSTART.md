# 🚀 SimpleChain - Quick Start

## ⚡ 5 Phút Để Chạy Demo

### Step 1: Chuẩn Bị

```bash
# Mở terminal/PowerShell
cd "c:\Kỳ 2 Năm 2\CTDL&GT\blockchain\project"

# Xem cấu trúc
dir

# Should show:
# docs/
# src/
# examples/
# tests/
# requirements.txt
# README.md
# ...
```

### Step 2: Chạy Demo Cơ Bản

```bash
# Chạy demo
cd examples
python basic_demo.py
```

**Output:**

```
======================================================================
  SIMPLECHAIN - Demo Cơ Bản
======================================================================

1. TẠOINFORMATION BLOCKCHAIN
...
✓ Blockchain hoàn tất!
```

### Step 3: Chạy Demo Network

```bash
python network_demo.py
```

**Output:**

```
======================================================================
  SIMPLECHAIN - Network Demo (Multi-Node)
======================================================================

1. TẠO NODES
...
Network Demo hoàn tất!
```

---

## 📚 Hiểu Biết Nhanh

### Blockchain là gì?

```
Blockchain = Linked List + Cryptography + Consensus

┌──────────┐    ┌──────────┐    ┌──────────┐
│ Block 0  │───▶│ Block 1  │───▶│ Block 2  │
│ Txs: []  │    │ Txs: [A] │    │ Txs: [B] │
└──────────┘    └──────────┘    └──────────┘
   hash0           hash1            hash2
                   prev=0           prev=1
```

### Main Ideas

| Concept         | Chi tiết                      |
| --------------- | ----------------------------- |
| **Block**       | Group transactions + metadata |
| **Transaction** | Transfer từ A → B             |
| **Mining**      | Find nonce để hash < target   |
| **Consensus**   | Proof of Work                 |
| **Chain**       | Linked blocks                 |
| **State**       | Account balances              |

---

## 💻 Code Snippets

### 1. Create Blockchain

```python
from src.blockchain import Blockchain

bc = Blockchain(difficulty=2)
print(f"Chain length: {len(bc.chain)}")  # 1 (genesis)
```

### 2. Add Accounts

```python
bc.get_account("0xAlice").balance = 1000
bc.get_account("0xBob").balance = 500

print(bc.get_balance("0xAlice"))  # 1000
```

### 3. Submit Transaction

```python
from src.transaction import Transaction

tx = Transaction("0xAlice", "0xBob", 100, 1)
bc.submit_transaction(tx)

print(f"Mempool: {bc.transaction_pool.size()}")  # 1
```

### 4. Mine Block

```python
miner = "0xMiner"
block = bc.mine_block(miner)

print(f"Block {block.index}: {block.hash[:10]}...")
print(f"Mined in {block.header.nonce} attempts")
```

### 5. Check Balances

```python
print(f"Alice: {bc.get_balance('0xAlice')}")  # 899 (1000-100-1)
print(f"Bob: {bc.get_balance('0xBob')}")      # 600 (500+100)
print(f"Miner: {bc.get_balance('0xMiner')}")  # 51 (50+1 fee)
```

### 6. Verify Chain

```python
is_valid = bc.is_valid_chain()
print(f"Chain valid: {is_valid}")  # True
```

---

## 🔍 Apa Itu Mining?

```python
# Mining = tìm nonce
# sao cho: SHA256(block_data + nonce) < target

from src.crypto import CryptoUtil

# Simulate mining
block_data = b"my_block_data"
difficulty = 2
target = CryptoUtil.calculate_target(difficulty)

nonce = 0
while True:
    hash_val = CryptoUtil.sha256(block_data + str(nonce).encode())

    if int(hash_val, 16) < target:
        print(f"Found! nonce={nonce}")
        break

    nonce += 1
```

---

## 📊 File Structure

```
project/
├── src/                          # Core modules
│   ├── crypto.py     (300 lines) # Hash, signature
│   ├── transaction.py (250 lines) # TX & Mempool
│   ├── block.py      (350 lines) # Block & mining
│   └── blockchain.py (350 lines) # Main chain
│
├── examples/                     # Demo scripts
│   ├── basic_demo.py            # Simple demo
│   └── network_demo.py          # Multi-node
│
├── docs/                        # Documentation
│   ├── ARCHITECTURE.md          # System design
│   ├── DESIGN.md                # Technical design
│   └── SECURITY.md              # Security & consensus
│
└── README.md                    # Overview
```

---

## 🧪 Common Tasks

### Task 1: Create Custom Transaction

```python
from src.blockchain import Blockchain
from src.transaction import Transaction
from src.crypto import SimpleWallet

bc = Blockchain()

# Create wallet
wallet = SimpleWallet()
bc.get_account(wallet.address).balance = 1000

# Create TX
tx = Transaction(
    sender=wallet.address,
    receiver="0xReceiver",
    amount=50,
    fee=0.5
)

# Sign & submit
tx.sign(wallet)
bc.submit_transaction(tx)

print(f"Signed TX: {tx.tx_id}")
```

### Task 2: Mine Multiple Blocks

```python
for i in range(3):
    print(f"\nMining block {i+1}...")

    # Add transactions
    for j in range(2):
        tx = Transaction(f"0xSender{j}", f"0xReceiver{j}", 10, 0.1)
        bc.submit_transaction(tx)

    # Mine
    block = bc.mine_block(f"0xMiner{i}")
    print(f"  ✓ Block: {block}")

print(f"\nTotal blocks: {len(bc.chain)}")
```

### Task 3: Network Sync

```python
from examples.network_demo import Node

# Create nodes
node_a = Node("NodeA")
node_b = Node("NodeB")

# Connect
node_a.connect_to(node_b)
node_b.connect_to(node_a)

# Broadcast TX
from src.transaction import Transaction

tx = Transaction("0xAlice", "0xBob", 50, 1)
node_a.broadcast_transaction(tx)

# Mine on A
block = node_a.mine_block("0xMiner")
node_a.broadcast_block(block)

# Check B
print(node_b.blockchain.get_chain_info())
```

---

## 📈 Learning Path

### Beginner

1. Read README.md
2. Run basic_demo.py
3. Understand block structure
4. Understand transaction flow

### Intermediate

1. Read ARCHITECTURE.md
2. Run network_demo.py
3. Understand mining
4. Understand consensus

### Advanced

1. Read DESIGN.md & SECURITY.md
2. Study crypto.py
3. Study blockchain.py
4. Implement extensions

---

## 🎯 Key Takeaways

### ✅ Blockchain Architecture

- Blocks linked by hash
- Transaction contained in blocks
- State updated by transactions

### ✅ Consensus (PoW)

- Find nonce: SHA256(data+nonce) < target
- Difficulty adjusts block time
- Expensive to attack (51%)

### ✅ Cryptography

- SHA256: One-way hash
- Merkle tree: Efficient verification
- Digital signature: Prove ownership

### ✅ P2P Network

- Nodes gossip transactions
- Nodes relay blocks
- Network eventually consistent

### ✅ State Management

- Account balances updated
- Mining rewards distributed
- Transactions atomic

---

## 🔗 Next Steps

1. **Try modifying code:**
   - Change difficulty dynamically
   - Implement PoS
   - Add smart contracts

2. **Add features:**
   - Persistent storage (JSON/DB)
   - REST API
   - Web dashboard

3. **Study real blockchain:**
   - Bitcoin source code
   - Ethereum source code
   - Compare architectures

4. **Learn more:**
   - Cryptography: ECDSA actual implementation
   - Networking: P2P protocols
   - Scaling: Layer 2, sharding

---

## ❓ FAQ

**Q: Phải cài gì để chạy?**
A: Chỉ cần Python 3.7+ (không cần external dependencies)

**Q: Mining bao lâu?**
A: Difficulty=2 → ~seconds, Difficulty=4 → ~minutes

**Q: Có thể dùng trong production?**
A: Không! Đây là educational. Dùng Bitcoin/Ethereum cho production.

**Q: Làm sao để học thêm?**
A: Xem docs/, đọc Mastering Bitcoin, study Bitcoin source code

**Q: Có malleability issue không?**
A: Có, nhưng simplified. Thực tế cần SegWit hoặc BIP62

---

**Ready to Explore Blockchain? 🚀**

```python
# Bắt đầu thôi!
python basic_demo.py
```
