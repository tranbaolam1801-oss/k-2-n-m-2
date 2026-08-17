# 🏛️ Kiến Trúc Hệ Thống SimpleChain

## 1. Tổng Quan Kiến Trúc

```
┌─────────────────────────────────────────────────────────────┐
│                     SimpleChain Network                      │
├─────────────────────────────────────────────────────────────┤
│                      Presentation Layer                      │
│  (CLI, API, Dashboard - User Interface)                     │
├─────────────────────────────────────────────────────────────┤
│                   Application Layer                          │
│  (Smart Contracts, Business Logic)                          │
├─────────────────────────────────────────────────────────────┤
│                    Consensus Layer                           │
│  (Proof of Work, Mining, Validation)                        │
├─────────────────────────────────────────────────────────────┤
│                    Blockchain Layer                          │
│  (Block, Transaction, Chain Validation)                     │
├─────────────────────────────────────────────────────────────┤
│                   Network Layer (P2P)                        │
│  (Node Communication, Broadcasting)                         │
├─────────────────────────────────────────────────────────────┤
│                    Storage Layer                             │
│  (Ledger, State DB, Cache)                                  │
└─────────────────────────────────────────────────────────────┘
```

## 2. Các Thành Phần Chính

### 2.1 Node

```
┌──────────────────────────────┐
│          Node                │
├──────────────────────────────┤
│ ┌────────────────────────┐  │
│ │   Blockchain Instance  │  │
│ │  - Chain of Blocks     │  │
│ │  - UTXOs/Balances      │  │
│ └────────────────────────┘  │
│              ▲               │
│              │               │
│ ┌────────────┴────────────┐  │
│ │   Transaction Pool     │  │
│ │   (Mempool)            │  │
│ └────────────┬────────────┘  │
│              │               │
│ ┌────────────▼────────────┐  │
│ │   Consensus Engine      │  │
│ │   - Mining             │  │
│ │   - Validation         │  │
│ └────────────┬────────────┘  │
│              │               │
│ ┌────────────▼────────────┐  │
│ │   Network Handler       │  │
│ │   - Send/Receive Blocks │  │
│ │   - Relay Transactions  │  │
│ └────────────────────────┘  │
│              ▲               │
└──────────────┼───────────────┘
               │
        ┌──────▼──────┐
        │   Network   │
        │   (P2P)     │
        └─────────────┘
```

### 2.2 Network Topology

```
     Node A (Miner)
        /    \
       /      \
      /        \
   Node B ---- Node C (Validator)
      |    \    /
      |     \  /
      |      \/
   Node D (Full Node)
```

## 3. Luồng Hoạt Động Chính

### 3.1 Luồng Tạo và Xác Thực Transaction

```
User -> Create Transaction
   │
   ├─> Sign with Private Key
   │
   ├─> Broadcast to Network (Mempool)
   │
   ├─> Nodes validate:
   │   ├─ Check Signature
   │   ├─ Check Sender Balance
   │   ├─ Check Fee
   │   └─ Add to Mempool
   │
   └─> Mine into Block
```

### 3.2 Luồng Mining và Block Creation

```
┌─────────────────────────────────────┐
│  1. Collect Transactions from Mempool│
└────────────┬────────────────────────┘
             │
┌────────────▼────────────────────────┐
│  2. Create Block with Transactions  │
│     - Block Header                  │
│     - Merkle Root Calculation       │
└────────────┬────────────────────────┘
             │
┌────────────▼────────────────────────┐
│  3. Proof of Work (PoW)             │
│     - Find nonce that satisfies    │
│     - Difficulty requirement        │
└────────────┬────────────────────────┘
             │
┌────────────▼────────────────────────┐
│  4. Broadcast Block to Network      │
└────────────┬────────────────────────┘
             │
┌────────────▼────────────────────────┐
│  5. Other nodes verify & add block  │
│     - Validate Block                │
│     - Check PoW                      │
│     - Update Chain                  │
└─────────────────────────────────────┘
```

## 4. Cấu Trúc Block

```
┌─────────────────────────┐
│       BLOCK HEADER      │
├─────────────────────────┤
│ Version         : 1     │
│ Previous Hash   : 256b  │
│ Merkle Root     : 256b  │
│ Timestamp       : uint  │
│ Difficulty     : uint   │
│ Nonce          : uint   │
├─────────────────────────┤
│       BLOCK BODY        │
├─────────────────────────┤
│ Transaction Count: N    │
│ ┌──────────────────┐   │
│ │  Transaction 1   │   │
│ ├──────────────────┤   │
│ │  Transaction 2   │   │
│ ├──────────────────┤   │
│ │     ....         │   │
│ ├──────────────────┤   │
│ │  Transaction N   │   │
│ └──────────────────┘   │
└─────────────────────────┘
```

## 5. Cấu Trúc Transaction

```
┌─────────────────────────┐
│     TRANSACTION         │
├─────────────────────────┤
│ ID (Hash)       : 256b  │
│ Version         : 1     │
│ Timestamp       : uint  │
│ Sender          : addr  │
│ Receiver        : addr  │
│ Amount          : value │
│ Fee             : value │
│ Signature       : 512b  │
│ Status          : int   │
│   (0:Pending,1:Confirmed, -1:Failed)
└─────────────────────────┘
```

## 6. Sơ Đồ Liên Kết Block

```
Block 0 (Genesis)
├─ Hash: 0x0000...
├─ Previous Hash: 0x0000...
├─ Merkle Root: 0xabcd...
├─ Transactions: [Tx0]
└─ Nonce: 12345

        ↓

Block 1
├─ Hash: 0xaaaa...
├─ Previous Hash: 0x0000... ◄── Liên kết
├─ Merkle Root: 0xdef0...
├─ Transactions: [Tx1, Tx2]
└─ Nonce: 54321

        ↓

Block 2
├─ Hash: 0xbbbb...
├─ Previous Hash: 0xaaaa... ◄── Liên kết
├─ Merkle Root: 0x1234...
├─ Transactions: [Tx3, Tx4, Tx5]
└─ Nonce: 99999
```

## 7. Merkle Tree (Hash Tree)

```
                    Merkle Root
                        │
          ┌─────────────┴─────────────┐
          │                           │
       Hash 01                     Hash 23
       /        \                 /        \
    Hash0     Hash1            Hash2     Hash3
    │         │               │         │
   Tx0       Tx1             Tx2       Tx3
```

**Ứng dụng:**

- Xác minh nhanh toàn bộ transaction
- Kích thước hash nhỏ (256 bit)
- Thay đổi một transaction → thay đổi Merkle Root

## 8. Luồng Consensus (Proof of Work)

```
Mining Process:
┌─────────────────────────────────────┐
│ SET nonce = 0                       │
└────────────┬────────────────────────┘
             │
┌────────────▼────────────────────────┐
│ Calculate: Hash = SHA256(Block Data,│
│                          nonce)     │
└────────────┬────────────────────────┘
             │
┌────────────▼────────────────────────┐
│ Check: Hash < Difficulty Target?   │
└────────────┬─────────┬──────────────┘
             │         │
           YES        NO
             │         │
          FOUND    ┌────▼─────────────┐
           │       │ nonce += 1       │
           │       │ Repeat           │
           │       └─────┬────────────┘
           │             │
           │        Loop again
           │
      ┌────▼──────────────┐
      │ Block is VALID    │
      │ Add to Chain      │
      │ Broadcast         │
      └───────────────────┘
```

## 9. State Management (Ledger)

```
Account State:
┌──────────────────────────┐
│ Address → Balance        │
├──────────────────────────┤
│ 0xABC... → 100 coins    │
│ 0xDEF... → 50 coins     │
│ 0x123... → 200 coins    │
└──────────────────────────┘

Smart Contract State:
┌──────────────────────────┐
│ Contract Address         │
│ → { Storage State }      │
├──────────────────────────┤
│ 0xCCC... →              │
│  ├─ owner: 0xABC...    │
│  ├─ totalSupply: 1000  │
│  └─ balances: {...}    │
└──────────────────────────┘
```

## 10. Luồng Sync Node Mới

```
New Node
   │
   ├─> Connect to Bootstrap Node
   │
   ├─> Request Blockchain History
   │
   ├─> Validate Each Block
   │   ├─ Check Hash
   │   ├─ Check PoW
   │   ├─ Check Transactions
   │
   ├─> Update Local State
   │   ├─ Process Transactions
   │   ├─ Update Balances
   │
   ├─> Listen to New Blocks
   │
   └─> Ready to Validate & Mine
```

## 11. Bảng So Sánh Cơ Chế Đồng Thuận

| Đặc điểm            | PoW     | PoS        | DPoS       | PBFT      |
| ------------------- | ------- | ---------- | ---------- | --------- |
| Tiêu thụ năng lượng | Cao     | Thấp       | Thấp       | Vừa       |
| Thời gian Finality  | Lâu     | Nhanh      | Nhanh      | Rất nhanh |
| Tập trung hóa       | Thấp    | Trung bình | Cao        | Cao       |
| Độ bảo mật          | Rất cao | Cao        | Trung bình | Cao       |
| Scalability         | Thấp    | Trung bình | Cao        | Cao       |

## 12. Các Tấn Công và Phòng Chống

### 51% Attack

- **Mô tả**: Kẻ tấn công kiểm soát >50% hash power
- **Hậu quả**: Có thể rewrite history, double spend
- **Phòng chống**: Phân tán miner, tăng network security

### Double Spending Attack

- **Mô tả**: Gửi cùng coin đến 2 người
- **Phòng chống**: Xác thực transaction, UTXO model

### 34% Attack (PoS)

- **Mô tả**: Kiểm soát >33% stake
- **Phòng chống**: Slashing penalty, voting protocol

### Sybil Attack

- **Mô tả**: Tạo nhiều node giả
- **Phòng chống**: PoW cost, reputation system

## 13. Mở Rộng và Cải Tiến

### Layer 2 Solutions

- **Payment Channels**: Off-chain transactions
- **Sidechains**: Parallel blockchain
- **Rollups**: Batch transactions

### Sharding

```
Chain được chia thành:
├─ Shard 1 (Tx0-Tx100)
├─ Shard 2 (Tx101-Tx200)
├─ Shard 3 (Tx201-Tx300)
└─ Beacon Chain (Coordination)
```

### Interoperability

- Cross-chain bridges
- Atomic swaps
- Interledger protocols

---

**Cập nhật**: March 2026
