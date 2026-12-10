// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;   // pinned on purpose: this version's default target emits only long-established EVM opcodes (no PUSH0), so no wallet, explorer or tracer can choke on the code

/// @title BasketBoard
/// @notice A public leaderboard of tokenized-stock baskets, kept entirely on Base.
///
/// Anyone with a wallet can save a basket by calling `save` and paying the gas themselves (well under a cent
/// on Base). Anyone can read the whole board with plain `board(i)` calls, so the website needs no server and no
/// indexer. The board keeps the newest MAX baskets; scoring happens off chain against live onchain NAV prices.
///
/// The contract holds no funds and has no owner: nothing here can be changed after deployment.
contract BasketBoard {
    /// @dev One entry = five storage slots. Holdings are packed exactly as the caller sent them:
    ///      up to 8 x (uint8 symbol id, uint16 weight in basis points, uint64 start NAV price with 8 decimals).
    struct Entry {
        address owner;   // who saved it
        uint40 t;        // race start, unix time
        bytes32 name;    // first 32 bytes of the basket name
        bytes32 h0;
        bytes32 h1;
        bytes32 h2;
    }

    uint256 public constant MAX = 500;          // baskets kept on the board
    uint256 public constant MAX_HOLDINGS = 8;
    uint256 public constant COOLDOWN = 60;      // seconds between saves from one address

    /// @dev Newest entries are appended; once full, the oldest slot is overwritten (ring starting at `head`).
    Entry[] public board;
    uint256 public head;
    mapping(address => uint64) public lastSave;

    event BasketSaved(address indexed owner, uint256 indexed index, bytes32 name);

    function count() external view returns (uint256) { return board.length; }

    /// @param payload `t` (5 bytes, big-endian unix time) ‖ `n` (1 byte, number of holdings) ‖ name (32 bytes,
    ///        zero-padded) ‖ n x 11 bytes of holdings. Total length is 38 + 11 * n.
    function save(bytes calldata payload) external {
        require(payload.length >= 38 + 11 && payload.length <= 38 + 11 * MAX_HOLDINGS, "length");
        uint256 n = uint256(uint8(payload[5]));
        require(n >= 1 && n <= MAX_HOLDINGS && payload.length == 38 + 11 * n, "holdings");

        uint40 t = uint40(bytes5(payload[0:5]));
        require(t + 7 days >= block.timestamp && t <= block.timestamp + 10 minutes, "start time");
        require(block.timestamp >= lastSave[msg.sender] + COOLDOWN, "wait a minute between saves");

        uint256 sum;
        for (uint256 i; i < n; ++i) {
            uint256 o = 38 + i * 11;
            require(uint16(bytes2(payload[o + 1:o + 3])) > 0, "weight");
            require(uint64(bytes8(payload[o + 3:o + 11])) > 0, "price");
            sum += uint16(bytes2(payload[o + 1:o + 3]));
        }
        require(sum <= 10_000, "over 100%");

        bytes calldata h = payload[38:payload.length];
        Entry memory e = Entry({
            owner: msg.sender,
            t: t,
            name: bytes32(payload[6:38]),
            h0: _window(h, 0),
            h1: _window(h, 32),
            h2: _window(h, 64)
        });

        uint256 index;
        if (board.length < MAX) {
            board.push(e);
            index = board.length - 1;
        } else {
            index = head;
            board[index] = e;
            head = (index + 1) % MAX;
        }
        lastSave[msg.sender] = uint64(block.timestamp);
        emit BasketSaved(msg.sender, index, e.name);
    }

    /// @dev 32 bytes of `h` starting at byte `o`, zero-padded on the right where `h` is shorter.
    function _window(bytes calldata h, uint256 o) internal pure returns (bytes32) {
        if (o >= h.length) return bytes32(0);
        uint256 end = o + 32 <= h.length ? o + 32 : h.length;
        return bytes32(h[o:end]);   // a short slice is zero-padded on the right
    }
}
