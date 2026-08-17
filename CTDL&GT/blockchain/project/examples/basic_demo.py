"""
Demo cơ bản - Chạy blockchain đơn giản
Tạo block, mining, xác thực chain
"""

import sys
sys.path.insert(0, '../src')

from blockchain import Blockchain
from transaction import Transaction
from block import Block, BlockHeader


def main():
    print("\n" + "="*70)
    print("  SIMPLECHAIN - Demo Cơ Bản")
    print("="*70 + "\n")
    
    # 1. Tạo blockchain
    print("1. TẠOINFORMATION BLOCKCHAIN")
    print("-" * 70)
    blockchain = Blockchain(difficulty=2, mining_reward=50)
    print(f"Khởi tạo thành công!")
    print(f"Genesis block: {blockchain.get_latest_block()}\n")
    
    # 2. Tạo accounts
    print("2. TẠO ACCOUNTS VÀ CẤP INITIAL BALANCE")
    print("-" * 70)
    
    accounts = {
        "0xAlice": 1000,
        "0xBob": 500,
        "0xCharlie": 750,
        "0xDiana": 300,
    }
    
    for address, balance in accounts.items():
        blockchain.get_account(address).balance = balance
        print(f"  {address}: {balance} coins")
    
    print()
    
    # 3. Tạo transactions
    print("3. TẠO VÀ SUBMIT TRANSACTIONS")
    print("-" * 70)
    
    transactions = [
        ("0xAlice", "0xBob", 50, 1, "Alice gửi Bob 50 coins"),
        ("0xBob", "0xCharlie", 30, 0.5, "Bob gửi Charlie 30 coins"),
        ("0xCharlie", "0xDiana", 25, 0.5, "Charlie gửi Diana 25 coins"),
        ("0xDiana", "0xAlice", 20, 0.5, "Diana gửi Alice 20 coins"),
    ]
    
    for sender, receiver, amount, fee, desc in transactions:
        tx = Transaction(sender, receiver, amount, fee)
        blockchain.submit_transaction(tx)
        print(f"  ✓ {desc}")
    
    print(f"  Pending transactions: {blockchain.transaction_pool.size()}\n")
    
    # 4. Mining
    print("4. MINING")
    print("-" * 70)
    
    miner = "0xMinerNode"
    
    print(f"Miner: {miner}")
    print(f"Mining block với {blockchain.transaction_pool.size()} transactions...")
    print()
    
    block = blockchain.mine_block(miner)
    
    if block:
        print(f"✓ Block mined thành công!")
        print(f"  Block hash: {block.hash}")
        print(f"  Nonce: {block.header.nonce}")
        print(f"  Transactions: {block.get_transaction_count()}")
    
    print()
    
    # 5. Thêm transactions mới
    print("5. THÊM TRANSACTIONS MỚI VÀ MINING BLOCK 2")
    print("-" * 70)
    
    new_transactions = [
        ("0xAlice", "0xDiana", 100, 2, "Alice gửi Diana 100 coins"),
        ("0xBob", "0xAlice", 50, 1, "Bob gửi Alice 50 coins"),
    ]
    
    for sender, receiver, amount, fee, desc in new_transactions:
        tx = Transaction(sender, receiver, amount, fee)
        blockchain.submit_transaction(tx)
        print(f"  ✓ {desc}")
    
    print(f"  Pending transactions: {blockchain.transaction_pool.size()}")
    print()
    
    print(f"Mining block 2...")
    blockchain.mine_block(miner)
    
    print()
    
    # 6. Xác thực chain
    print("6. KIỂM TOÀN BỘ BLOCKCHAIN")
    print("-" * 70)
    
    is_valid = blockchain.is_valid_chain()
    print(f"Chain valid: {is_valid}")
    print()
    
    # 7. In chain info
    print("7. THÔNG TIN BLOCKCHAIN")
    print("-" * 70)
    
    info = blockchain.get_chain_info()
    print(f"  Chain length: {info['length']}")
    print(f"  Difficulty: {info['difficulty']}")
    print(f"  Total transactions: {info['total_transactions']}")
    print(f"  Accounts: {info['accounts']}")
    print(f"  Pending transactions: {info['pending_transactions']}")
    
    print()
    
    # 8. In trạng thái accounts
    print("8. TRẠNG THÁI TÀI KHOẢN CUỐI CÙNG")
    print("-" * 70)
    
    for address in sorted(accounts.keys()) + [miner, "SYSTEM"]:
        balance = blockchain.get_balance(address)
        if balance > 0 or address in accounts:
            print(f"  {address}: {balance} coins")
    
    print()
    
    # 9. In chi tiết blocks
    print("9. CHI TIẾT BLOCKS")
    print("-" * 70)
    
    for i, block in enumerate(blockchain.chain):
        print(f"\nBlock #{block.index}")
        print(f"  Hash: {block.hash}")
        print(f"  Previous Hash: {block.header.previous_hash}")
        print(f"  Timestamp: {block.header.timestamp}")
        print(f"  Transactions: {block.get_transaction_count()}")
        print(f"  PoW Valid: {block.verify_pow()}")
        
        if block.get_transaction_count() > 0 and i > 0:  # Skip genesis
            print(f"  Transaction details:")
            for tx in block.transactions[:3]:  # Show first 3
                if tx.sender != "SYSTEM":
                    print(f"    • {tx.sender[:12]}... → {tx.receiver[:12]}...: {tx.amount} coins")
    
    print()
    
    # 10. Summary
    print("10. TÓM TẮT")
    print("-" * 70)
    
    print(f"✓ Đã tạo blockchain với {len(blockchain.chain)} blocks")
    print(f"✓ Tổng {info['total_transactions']} transactions")
    print(f"✓ Chain hợp lệ: {is_valid}")
    print(f"✓ {info['accounts']} accounts active")
    
    print("\n" + "="*70)
    print("Demo hoàn tất!")
    print("="*70 + "\n")


if __name__ == "__main__":
    main()
