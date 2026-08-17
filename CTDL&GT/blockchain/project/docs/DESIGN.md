# 📐 Thiết Kế Chi Tiết SimpleChain

## 1. Cấu Trúc Block

### 1.1 Block Header

```python
# Pseudocode
class BlockHeader:
    version: int                    # Phiên bản protocol
    previous_hash: bytes           # Hash của block trước (256 bits)
    merkle_root: bytes             # Hash Merkle Tree transactions
    timestamp: int                 # Thời gian tạo (Unix timestamp)
    difficulty_target: int         # Độ khó mining hiện tại
    nonce: int                     # Number used once (dùng trong PoW)
```

### 1.2 Block Body

```python
class Block:
    header: BlockHeader            # Header
    transactions: List[Transaction]# Danh sách transaction

    def hash(self) -> str:
        return SHA256(self.header)
```

### 1.3 Ví Dụ Block JSON

```json
{
  "index": 1,
  "timestamp": 1711000000,
  "previous_hash": "0000aabbccdd...",
  "merkle_root": "5f8c3a9b2e1f...",
  "difficulty": 4,
  "nonce": 12345,
  "transactions": [
    {
      "id": "tx001",
      "from": "Alice",
      "to": "Bob",
      "amount": 50,
      "timestamp": 1711000001,
      "signature": "signed_data..."
    }
  ],
  "hash": "0000f1a2b3c4..."
}
```

## 2. Cấu Trúc Transaction

### 2.1 Transaction Fields

```python
class Transaction:
    id: str                        # Transaction ID (hash)
    version: int                   # Version
    timestamp: int                 # Khi tạo
    sender: str                    # Địa chỉ người gửi
    receiver: str                  # Địa chỉ người nhận
    amount: float                  # Số tiền gửi
    fee: float                     # Phí mạng
    signature: str                 # Chữ ký số
    status: str                    # pending, confirmed, failed

    def hash(self) -> str:
        return SHA256(all_fields)
```

### 2.2 Ví Dụ Transaction

```json
{
  "id": "abc123def456...",
  "version": 1,
  "timestamp": 1711000001,
  "sender": "0x1234567890abcdef",
  "receiver": "0x9876543210fedcba",
  "amount": 10.5,
  "fee": 0.1,
  "signature": "signature_here...",
  "status": "confirmed"
}
```

## 3. Các Khái Niệm Quan Trọng

### 3.1 Hash Function (SHA-256)

**Định nghĩa**: Hàm một chiều mã hóa dữ liệu thành chuỗi 256 bit

```
Input: "Hello World"
↓
SHA-256
↓
Output: a591a6d40bf420404a011733cfb7b190d62c65bf0bcda32b57b277d9ad34146

Tính chất:
├─ Deterministic: Input giống → Output giống
├─ Fast: Tính toán nhanh
├─ One-way: Không thể reverse (bảo mật)
├─ Avalanche effect: Thay đổi 1 bit → Hash hoàn toàn khác
└─ Collision resistant: Rất khó tìm 2 input cùng output
```

### 3.2 Digital Signature (ECDSA)

**Definitions**: Sử dụng cặp khóa (public, private)

```
Signing:
  Input: Message + Private Key
  ↓
  ECDSA Sign
  ↓
  Output: Signature (128 bytes)

Verification:
  Input: Message + Signature + Public Key
  ↓
  ECDSA Verify
  ↓
  Output: Valid/Invalid
```

### 3.3 Merkle Root

```
Ứng dụng: Xác minh tất cả transaction trong block

Ví dụ:
          Root
          /  \
       H01    H23
       / \    / \
      H0 H1  H2 H3
      |  |   |  |
      T0 T1  T2 T3

Thay đổi T1 → thay đổi H1 → thay đổi H01 → thay đổi Root
```

### 3.4 Merkle Proof

```
Để chứng minh T1 trong block:
  - Cần: H0, H23, Root
  - Tính: H01 = SHA256(H0 + H1')
  - Tính: Root' = SHA256(H01 + H23)
  - So sánh: Root == Root' ✓
```

## 4. Cơ Chế Đồng Thuận - Proof of Work

### 4.1 Nguyên Tắc Hoạt Động

```
PoW = Proof of Work (Chứng minh công việc)

Mining:
1. Lấy block cần mine
2. Tìm nonce sao cho: SHA256(block_data + nonce) < Target
3. Target phụ thuộc vào Difficulty

Ví dụ Difficulty = 4 (4 chữ số 0 ở đầu):
  nonce=1:   SHA256(block+1)   = f7a8b3e2... ✗
  nonce=2:   SHA256(block+2)   = a5c2d9f1... ✗
  ...
  nonce=12345: SHA256(block+12345) = 0000f1a2... ✓ FOUND!
```

### 4.2 Công Thức Tính Difficulty

```
Target = (0xFFFF << 208) / Difficulty

Nếu Difficulty = 1:
  Target = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF

Nếu Difficulty = 4 (yêu cầu 4 zero):
  Target = 0x0000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF

Công việc: Tìm hash < Target
```

### 4.3 Khó độ Điều Chỉnh

```
Mục tiêu: Block time = ~10 phút

Công thức điều chỉnh:
  New_Difficulty = Old_Difficulty × (Target_Time / Actual_Time)

Ví dụ:
  - Mode 2016 block với 10 min/block = 20160 min
  - Nếu thực tế 18000 min → Tăng độ khó
  - New_Diff = Old_Diff × (20160 / 18000) = Old_Diff × 1.12
```

### 4.4 Pseudocode Mining

```
def mine_block(block, difficulty):
    target = calculate_target(difficulty)
    nonce = 0

    while True:
        block.nonce = nonce
        block_hash = SHA256(block.serialize())

        if int(block_hash, 16) < target:
            return block  # Found valid nonce!

        nonce += 1
```

## 5. Cấu Trúc Blockchain

### 5.1 Chain Validation

```
Kiểm tra tính hợp lệ:

Cho mỗi block:
  1. Hash phải có format PoW (leading zeros)
  2. Hash phải == SHA256(block_data)
  3. Previous hash phải == hash block trước
  4. Tất cả transaction hợp lệ
  5. Merkle root đúng
  6. Timestamp > block trước
  7. Nonce lần đầu tiên (keine reuse)
```

### 5.2 Chain Reorg (Reorganization)

```
Nếu tìm được chain dài hơn (longer fork):

Original Chain:
  Block 0 → Block 1 → Block 2 → Block 3

Competing Chain:
  Block 0 → Block 1 → Block 2' → Block 3' → Block 4'

Nếu Competing Chain hợp lệ:
  → Thay thế Original Chain
  → Revert Tx từ Block 2, 3
  → Apply Tx từ Block 2', 3', 4'
```

## 6. Account Model vs UTXO Model

### 6.1 Account Model (Ethereum)

```
State: Mappings Address → Balance

Example:
  Alice: 100 coins
  Bob: 50 coins
  Charlie: 200 coins

Transaction:
  Alice → Bob: 10 coins

  Result:
    Alice: 90 coins ✓
    Bob: 60 coins ✓
```

**Ưu điểm**: Đơn giản, dễ hiểu, phù hợp Smart Contracts

**Nhược điểm**: Phức tạp trong scalability, state explosion

### 6.2 UTXO Model (Bitcoin)

```
UTXO = Unspent Transaction Output

Transaction Input = Previous Output (được spend)
Transaction Output = New UTXO (để chi tiêu sau)

Example:
  TX1:
    Input: None (Coinbase)
    Output: Alice gets 50 coins

  TX2:
    Input: TX1 Output (50 coins)
    Output: Bob gets 50 coins

TX2 "spends" TX1's output
TX1's output không thể dùng lại (double spend)
```

**Ưu điểm**: Parallelizable, rõ ràng state

**Nhược điểm**: Phức tạp hơn, không phù hợp smart contracts

## 7. Bảo Mật Transaction

### 7.1 Transaction Validation

```
Cho transaction T:
  1. Syntax check:
     - Tất cả field hợp lệ
     - Signature format đúng

  2. Semantic check:
     - Sender có funds (balance >= amount + fee)
     - Sender ≠ Receiver
     - Amount > 0

  3. Signature verification:
     - Verify signature using sender's public key
     - Prevent transaction forgery

  4. Replay protection:
     - Check nonce (trong Account Model)
     - Prevent replay attack
```

### 7.2 Chống Double Spending

```
Mechanism 1: Consensus (PoW)
  - Block được confirm nhiều block → very expensive redo
  - 51% attack cần >50% hash power

Mechanism 2: UTXO Model (Bitcoin)
  - Một output chỉ spend 1 lần
  - Conflicting Tx rejected

Mechanism 3: Mempool
  - Theo dõi pending tx
  - Reject conflicting tx
```

## 8. Smart Contracts (Basic Support)

### 8.1 Cấu Trúc Smart Contract

```python
class SmartContract:
    address: str                   # Địa chỉ contract
    creator: str                   # Người tạo
    code: str                      # Bytecode hoặc source
    storage: Dict[str, Any]        # Persistent state
    balance: float                 # Ether/coins
```

### 8.2 Ví Dụ Smart Contract (Simple)

```python
# Simple Voting Contract
contract Voting:
    owner: address
    proposals: mapping(uint => Proposal)
    voters: mapping(address => bool)

    function createProposal(description):
        requires: msg.sender == owner
        proposal = Proposal(description, 0)
        proposals[id] = proposal

    function vote(proposal_id):
        requires: not voters[msg.sender]
        voters[msg.sender] = True
        proposals[proposal_id].votes += 1

    function getWinner():
        return max(proposals by votes)
```

## 9. Networking & Propagation

### 9.1 Transaction Broadcast

```
User Node (N1):
  1. Create & Sign Tx
  2. Add to Local Mempool
  3. Send to connected peers
     ├─ Node N2
     ├─ Node N3
     └─ Node N4

  N2, N3, N4:
    1. Validate Tx
    2. Add to Mempool
    3. Relay to their peers

  → Flood fill: Tx reaches entire network
     (Redundancy ensures delivery)
```

### 9.2 Block Propagation

```
Miner Node:
  1. Find valid PoW → Mine block
  2. Add to local chain
  3. Broadcast block

Peer Nodes:
  1. Receive block
  2. Validate:
     ├─ PoW valid?
     ├─ All tx valid?
     ├─ Links to chain?
  3. Add to chain
  4. Relay to peers

Result: All nodes converge to same chain
```

## 10. State Root & Merkle Proof

### 10.1 State Root

```
State Tree (Merkle Tree):
  Leaf: Account balances

StateRoot = Merkle Root of all accounts

Benefit:
  - Compact (256 bit)
  - Prove account state without full state
  - Light client support
```

### 10.2 Light Client

```
Full Node: Lưu trữ toàn bộ blockchain (GB+)
Light Client: Chỉ lưu headers + merkle proofs (KB)

Light Client verification:
  1. Store block headers
  2. Verify PoW of latest block
  3. Request merkle proof for account
  4. Verify proof against state root
  5. ✓ Confirmed!
```

---

**Last Updated**: March 2026
