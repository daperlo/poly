#######################################
# Manual FDM-style polynomialization  #
#######################################

# Run this file from fdm-main/fdm-main:
# sage: load('../../pd/fdm_input_example.sage')

load('fdm.sage')
load('../../pd/pd.sage')

# 1. Define variables as in FDM.
var('x y t')

# 2. Define the original problem by hand.
# Replace this block with your own system.
problem = Initial_problem(
    [x, y],
    [
        sin(exp(y)),
        exp(x),
    ],
    [1, 1],
    1
)

# 3. Polynomialize the problem.
# poly_problem is an ordinary FDM Initial_problem with extended variables.
# poly_system stores substitutions and print helpers.
poly_problem, poly_system = pd_polynomialize_problem(
    problem,
    upper_bound=10,
    time_var=t,
    allow_laurent=True,
    print_result=True
)

# 4. Optional: inspect the FDM-style polynomialized problem.
print("")
print("FDM Initial_problem after polynomialization:")
pd_print_problem(poly_problem)

# 5. Now poly_problem can be passed to FDM numerical methods, for example:
# P = erk(poly_problem, N=100)
