.PHONY: deploy, claim

DEFAULT_ANVIL_PRIVATE_KEY := --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
ANVIL_PRIVATE_KEY_FOR_GAS_PAYER := 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d

NETWORK_ARGS_DEPLOY := --rpc-url http://localhost:8545 $(DEFAULT_ANVIL_PRIVATE_KEY) --broadcast
NETWORK_ARGS_CLAIM := --rpc-url http://localhost:8545 --private-key $(ANVIL_PRIVATE_KEY_FOR_GAS_PAYER) --broadcast

deploy:
	@forge script script/DeployMerkleAirdrop.s.sol:DeployMerkleAirdrop $(NETWORK_ARGS_DEPLOY)

claim:
	@forge script script/Interact.s.sol $(NETWORK_ARGS_CLAIM)