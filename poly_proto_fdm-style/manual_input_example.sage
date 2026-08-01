################################
# Manual polynomialization     #
################################

# Run this file from the project root:
# sage: load('pd/manual_input_example.sage')

load('pd/pd.sage')

var('x y a')

# Replace this system with your own equations.
system = [
    (x, x*sin(a*x) + y),
    (y, exp(x)),
]

poly_system = polynomialize(
    system,
    parameters=[a],
    upper_bound=10,
    allow_laurent=True
)

poly_system.print()

print("")
print("Variables for the next stage:")
print(poly_system.state_variables())

print("")
print("Right-hand sides for the next stage:")
print(poly_system.rhs(True))
