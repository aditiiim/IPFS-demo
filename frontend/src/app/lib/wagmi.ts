import { getDefaultConfig } from '@rainbow-me/rainbowkit';
// Imports RainbowKit’s helper function for generating a default wallet configuration.
// This config is used by Wagmi + RainbowKit to enable wallet connections.

import { defineChain } from 'viem';
// Imports a utility from viem that lets you define a custom blockchain network (chain).

export const rootstockTestnet = defineChain({
  // Define a custom chain object for Rootstock Testnet (RSK Testnet).

  id: 31,
  // Unique chain ID for Rootstock Testnet.

  name: 'Rootstock Testnet',
  // Human-readable name for the chain.

  network: 'rootstock-testnet',
  // Network slug used internally by Wagmi/Viem.

  nativeCurrency: {
    decimals: 18,
    // Number of decimals the native token uses (like ETH).

    name: 'Test Smart Bitcoin',
    // Full name of Rootstock's testnet currency.

    symbol: 'tRBTC',
    // Symbol for the token (testnet RBTC).
  },

  rpcUrls: {
    // RPC endpoints the app will use to connect to Rootstock Testnet.

    default: { http: ['https://public-node.testnet.rsk.co'] },
    // Primary RPC URL.

    public: { http: ['https://public-node.testnet.rsk.co'] },
    // Public RPC URL (same endpoint), used as fallback.
  },

  blockExplorers: {
    // Configuration for showing links to blockchain explorer.

    default: {
      name: 'RSK Testnet Explorer',
      url: 'https://explorer.testnet.rsk.co',
      // Explorer where users can view transactions, blocks, and contract info.
    },
  },

  testnet: true,
  // Marks this chain as a testnet (important for wallets to show warnings).
});

export const config = getDefaultConfig({
  // Creates the main configuration object for Wagmi + RainbowKit.

  appName: 'IPFS File Storage',
  // Name of your dApp shown in wallet connection popups.

  projectId: process.env.NEXT_PUBLIC_WALLET_CONNECT_PROJECT_ID || 'your-project-id',
  // WalletConnect project ID (required for enabling mobile/QR-based connections).
  // Loaded from environment variables; falls back to a placeholder if missing.

  chains: [rootstockTestnet],
  // Registers the custom Rootstock Testnet chain defined above.

  ssr: true,
  // Enables Server-Side Rendering compatibility for Next.js App Router.
});
