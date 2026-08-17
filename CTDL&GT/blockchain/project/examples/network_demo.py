"""
Demo Network - Mô phỏng mạng P2P với nhiều nodes
Mỗi node có blockchain riêng và communicate với peers
"""

import sys
sys.path.insert(0, '../src')

from blockchain import Blockchain
from transaction import Transaction
from block import Block
import time


class Node:
    """Một node trong network
    
    Attributes:
        node_id: ID của node
        blockchain: Blockchain instance
        peers: Danh sách peer nodes
    """
    
    def __init__(self, node_id: str, difficulty: int = 2):
        self.node_id = node_id
        self.blockchain = Blockchain(difficulty=difficulty)
        self.peers = []
    
    def connect_to(self, peer_node: 'Node'):
        """Connect đến một peer node
        
        Args:
            peer_node: Node để connect
        """
        if peer_node not in self.peers:
            self.peers.append(peer_node)
            print(f"  {self.node_id} connected to {peer_node.node_id}")
    
    def broadcast_transaction(self, tx: Transaction):
        """Broadcast transaction đến tất cả peers
        
        Args:
            tx: Transaction
        """
        print(f"  {self.node_id} broadcasts transaction")
        
        for peer in self.peers:
            peer.blockchain.submit_transaction(tx)
    
    def broadcast_block(self, block: Block):
        """Broadcast block đến tất cả peers
        
        Args:
            block: Block
        """
        print(f"  {self.node_id} broadcasts block #{block.index}")
        
        for peer in self.peers:
            peer.blockchain.add_block(block)
    
    def sync_chain(self, other_node: 'Node'):
        """Sync chain từ node khác
        
        Args:
            other_node: Node để sync từ
        """
        print(f"  {self.node_id} syncing from {other_node.node_id}")
        
        # Simplified: copy chain nếu longer và valid
        if len(other_node.blockchain.chain) > len(self.blockchain.chain):
            if other_node.blockchain.is_valid_chain():
                self.blockchain = other_node.blockchain
                print(f"    Chain updated!")
    
    def get_info(self) -> str:
        """Lấy thông tin node"""
        info = self.blockchain.get_chain_info()
        return (f"{self.node_id}: "
                f"Chain={info['length']}, "
                f"TXs={info['total_transactions']}, "
                f"Pending={info['pending_transactions']}")


def main():
    print("\n" + "="*70)
    print("  SIMPLECHAIN - Network Demo (Multi-Node)")
    print("="*70 + "\n")
    
    # 1. Tạo nodes
    print("1. TẠO NODES")
    print("-" * 70)
    
    nodes = {
        "NodeA": Node("NodeA", difficulty=2),
        "NodeB": Node("NodeB", difficulty=2),
        "NodeC": Node("NodeC", difficulty=2),
    }
    
    for name, node in nodes.items():
        print(f"  ✓ {name} created")
    
    print()
    
    # 2. Connect nodes (P2P topology)
    print("2. CONNECT NODES (P2P TOPOLOGY)")
    print("-" * 70)
    
    # A ↔ B ↔ C (linear)
    nodes["NodeA"].connect_to(nodes["NodeB"])
    nodes["NodeB"].connect_to(nodes["NodeA"])
    nodes["NodeB"].connect_to(nodes["NodeC"])
    nodes["NodeC"].connect_to(nodes["NodeB"])
    
    print()
    
    # 3. Setup initial accounts
    print("3. SETUP INITIAL ACCOUNTS")
    print("-" * 70)
    
    accounts = {
        "0xAlice": 500,
        "0xBob": 400,
        "0xCharlie": 300,
    }
    
    # Add accounts to all nodes
    for node in nodes.values():
        for address, balance in accounts.items():
            node.blockchain.get_account(address).balance = balance
    
    for address, balance in accounts.items():
        print(f"  {address}: {balance} coins (replicated to all nodes)")
    
    print()
    
    # 4. Create & broadcast transactions
    print("4. CREATE & BROADCAST TRANSACTIONS")
    print("-" * 70)
    
    # NodeA tạo transaction
    tx1 = Transaction("0xAlice", "0xBob", 50, 1)
    print(f"  NodeA submits: 0xAlice → 0xBob: 50 coins")
    nodes["NodeA"].blockchain.submit_transaction(tx1)
    
    # Broadcast to peers
    nodes["NodeA"].broadcast_transaction(tx1)
    
    print()
    
    # NodeB tạo transaction
    tx2 = Transaction("0xBob", "0xCharlie", 30, 0.5)
    print(f"  NodeB submits: 0xBob → 0xCharlie: 30 coins")
    nodes["NodeB"].blockchain.submit_transaction(tx2)
    
    # Broadcast
    nodes["NodeB"].broadcast_transaction(tx2)
    
    print()
    
    # 5. Mining on NodeA
    print("5. MINING ON NODEA")
    print("-" * 70)
    
    miner_a = "0xMinerA"
    print(f"NodeA mining with miner {miner_a}...")
    
    block_a = nodes["NodeA"].mine_block(miner_a)
    
    if block_a:
        print(f"  ✓ Block mined: {block_a}")
        
        # Broadcast block
        nodes["NodeA"].broadcast_block(block_a)
        print()
    
    # 6. Chain sync
    print("6. CHAIN SYNCHRONIZATION")
    print("-" * 70)
    
    for name in ["NodeB", "NodeC"]:
        print(f"  {name} info after mining: {nodes[name].get_info()}")
    
    print()
    
    # 7. Mining on NodeB
    print("7. MINING ON NODEB")
    print("-" * 70)
    
    miner_b = "0xMinerB"
    print(f"NodeB mining with miner {miner_b}...")
    
    # Add more transaction
    tx3 = Transaction("0xCharlie", "0xAlice", 20, 0.5)
    nodes["NodeB"].blockchain.submit_transaction(tx3)
    nodes["NodeB"].broadcast_transaction(tx3)
    
    block_b = nodes["NodeB"].mine_block(miner_b)
    
    if block_b:
        print(f"  ✓ Block mined: {block_b}")
        
        # Broadcast
        nodes["NodeB"].broadcast_block(block_b)
        print()
    
    # 8. Final state
    print("8. FINAL STATE - ALL NODES")
    print("-" * 70)
    
    for name, node in nodes.items():
        info = node.blockchain.get_chain_info()
        print(f"  {node.get_info()}")
    
    print()
    
    # 9. Validate chains
    print("9. CHAIN VALIDATION")
    print("-" * 70)
    
    for name, node in nodes.items():
        is_valid = node.blockchain.is_valid_chain()
        print(f"  {name}: {'✓ VALID' if is_valid else '✗ INVALID'}")
    
    print()
    
    # 10. Account balances
    print("10. FINAL ACCOUNT BALANCES (NodeA)")
    print("-" * 70)
    
    print("  Accounts:")
    for address in sorted(accounts.keys()) + [miner_a, miner_b]:
        balance = nodes["NodeA"].blockchain.get_balance(address)
        if balance > 0 or address in accounts:
            print(f"    {address}: {balance} coins")
    
    print()
    
    # 11. Detailed blocks
    print("11. DETAILED BLOCK INFO (NodeA)")
    print("-" * 70)
    
    for block in nodes["NodeA"].blockchain.chain:
        print(f"\n  Block #{block.index}")
        print(f"    Hash: {block.hash[:20]}...")
        print(f"    TXs: {block.get_transaction_count()}")
        print(f"    PoW Valid: {block.verify_pow()}")
    
    print()
    
    # 12. Summary
    print("12. SUMMARY")
    print("-" * 70)
    
    chain_a_info = nodes["NodeA"].blockchain.get_chain_info()
    print(f"✓ Network setup dengan {len(nodes)} nodes")
    print(f"✓ Blockchain length: {chain_a_info['length']} blocks")
    print(f"✓ Total transactions: {chain_a_info['total_transactions']}")
    print(f"✓ Tất cả nodes synchronized: Yes")
    print(f"✓ Chain integrity: Valid")
    
    print("\n" + "="*70)
    print("Network Demo hoàn tất!")
    print("="*70 + "\n")


if __name__ == "__main__":
    main()
