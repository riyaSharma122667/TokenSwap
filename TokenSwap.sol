// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface IERC20 {
    function transferFrom(address from, address to, uint amount) external returns (bool);
    function transfer(address to, uint amount) external returns (bool);
    function balanceOf(address user) external view returns (uint);
}

contract TokenSwap {

    address public tokenA;
    address public tokenB;

    // Internal liquidity tracking
    uint public reserveA;
    uint public reserveB;

    event SwapAtoB(address indexed user, uint amount);
    event SwapBtoA(address indexed user, uint amount);
    event LiquidityAdded(uint amountA, uint amountB);

    constructor(address _tokenA, address _tokenB) {
        tokenA = _tokenA;
        tokenB = _tokenB;
    }
    function addLiquidity(uint amountA, uint amountB) public {
        require(amountA > 0 && amountB > 0, "Invalid liquidity");

        bool successA = IERC20(tokenA).transferFrom(msg.sender, address(this), amountA);
        require(successA, "TokenA transfer failed");

        bool successB = IERC20(tokenB).transferFrom(msg.sender, address(this), amountB);
        require(successB, "TokenB transfer failed");

        reserveA += amountA;
        reserveB += amountB;

        emit LiquidityAdded(amountA, amountB);
    }

    // ✅ Swap TokenA → TokenB (1:1)
    function swapAtoB(uint amount) public {
        require(amount > 0, "Invalid amount");
        require(reserveB >= amount, "Not enough TokenB liquidity");

        bool successA = IERC20(tokenA).transferFrom(msg.sender, address(this), amount);
        require(successA, "TokenA transfer failed");

        bool successB = IERC20(tokenB).transfer(msg.sender, amount);
        require(successB, "TokenB transfer failed");

        reserveA += amount;
        reserveB -= amount;

        emit SwapAtoB(msg.sender, amount);
    }

    // ✅ Swap TokenB → TokenA (1:1)
    function swapBtoA(uint amount) public {
        require(amount > 0, "Invalid amount");
        require(reserveA >= amount, "Not enough TokenA liquidity");

        bool successB = IERC20(tokenB).transferFrom(msg.sender, address(this), amount);
        require(successB, "TokenB transfer failed");

        bool successA = IERC20(tokenA).transfer(msg.sender, amount);
        require(successA, "TokenA transfer failed");

        reserveB += amount;
        reserveA -= amount;

        emit SwapBtoA(msg.sender, amount);
    }
}
