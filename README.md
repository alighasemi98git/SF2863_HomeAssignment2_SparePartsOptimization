# Home Assignment 2 – SF2863 Systems Engineering, 2024

## Overview
This report presents our solution to Home Assignment 2 of SF2863 Systems Engineering (2024). The assignment focuses on **spare parts optimization** for aircraft Line Replaceable Units (LRUs) and demonstrates **Marginal Allocation** and **Dynamic Programming** approaches to minimize the expected number of grounded airplanes (EBO) while considering budget constraints.  

The report explains the **mathematical modeling**, **problem formulation**, and **solution approach**. It does **not include code explanations**, but contains the relevant plots, tables, and results derived from the simulations.

## Contents
1. **Marginal Allocation Approach**  
   - Definition of functions and assumptions  
   - Calculation of EBO for initial spare configurations  
   - Efficient points and efficient curve for budget `C_budget = 500`  
   - Comparison of EBO for different configurations  

2. **Dynamic Programming Approach**  
   - Definition of states, stages, decisions, state-update equations, and recursive value function  
   - Solution for single LRU type (LRU1) with `C_budget = 50`  
   - Solution for all LRUs across varying budgets (`C_budget = 0, 100, 150, 350, 500`)  
   - Comparison of dynamic programming results with marginal allocation efficient solutions  
   - Analysis of configurations when limiting spare parts per LRU type  

3. **Results and Discussion**  
   - Summary of optimal spare parts allocations  
   - Plots of EBO versus total cost  
   - Insights on trade-offs between cost and grounded airplanes  

## Notes
- The report is self-contained: all definitions, calculations, and results are presented without requiring access to code.  
- Figures and tables illustrate the impact of different spare parts configurations on system performance.  
- The report is intended to clearly communicate our approach and findings within **8 pages**.

