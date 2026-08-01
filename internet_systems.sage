############################################
# Internet/literature polynomialization set #
############################################

_pd_internet_loaded = False

for _pd_internet_file in [
    'pd.sage',
    'pd/pd.sage',
    '../../pd/pd.sage',
]:
    if not _pd_internet_loaded:
        try:
            load(_pd_internet_file)
            _pd_internet_loaded = True
        except Exception:
            pass

if not _pd_internet_loaded:
    raise IOError("Cannot find pd.sage. Run Sage from the project root or from the pd folder.")


def _pd_internet_emit(text="", output_handle=None):
    print(text)
    if output_handle is not None:
        output_handle.write(str(text) + "\n")


def _pd_internet_format_system(system):
    return "\n".join(["  {}' = {}".format(x, rhs) for x, rhs in system])


def pd_internet_polynomialization_cases():
    var('x y z u T A Ea Ru c1 c2 c3 c4 a b K V alpha beta gamma delta n')
    var('m1 m2 m3 p1 p2 p3 S P X Y Z E')

    cases = []

    cases.append({
        "name": "biocham_exp_A",
        "source": "BIOCHAM manual, command polynomialize_ode, example A' = exp(A).",
        "url": "https://contraintes.inria.fr/biocham/doc/index.html",
        "system": [(x, exp(x))],
        "kwargs": {"upper_bound": 5},
        "expected": [
            "B = exp(A)",
            "A' = B",
            "B' = B^2",
        ],
    })

    cases.append({
        "name": "qbee_exp_double",
        "source": "QBee polynomialization documentation example.",
        "url": "https://qbee.readthedocs.io/en/latest/polynomialization.html",
        "system": [(x, exp(x) + exp(2*x))],
        "kwargs": {"upper_bound": 5},
        "expected": [
            "w_0 = exp(x)",
            "x' = w_0^2 + w_0",
            "w_0' = w_0*(w_0^2 + w_0)",
        ],
    })

    cases.append({
        "name": "qbee_sin_input",
        "source": "QBee polynomialization documentation, x' = x*sin(a*x)+u.",
        "url": "https://qbee.readthedocs.io/en/latest/polynomialization.html",
        "system": [(x, x*sin(a*x) + u)],
        "kwargs": {"parameters": [a], "inputs": [u], "upper_bound": 8},
        "expected": [
            "w_0 = sin(a*x)",
            "w_1 = cos(a*x)",
            "x' = u + w_0*x",
            "w_0' = a*w_1*(u + w_0*x)",
            "w_1' = -a*w_0*(u + w_0*x)",
        ],
    })

    cases.append({
        "name": "qbee_laurent_sin_inverse",
        "source": "QBee polynomialization and Laurent monomials example.",
        "url": "https://qbee.readthedocs.io/en/latest/polynomialization.html",
        "system": [(x, sin(1/x))],
        "kwargs": {"upper_bound": 8, "allow_laurent": True},
        "expected": [
            "w_0 = sin(1/x)",
            "w_1 = cos(1/x)",
            "x' = w_0",
            "w_0' = -w_0*w_1/x^2",
            "w_1' = w_0^2/x^2",
        ],
    })

    cases.append({
        "name": "qbee_combustion_A1",
        "source": "QBee README, A1 combustion system from Swischuk et al. 2020.",
        "url": "https://qbee.readthedocs.io/en/latest/",
        "system": [
            (c1, -A*exp(-Ea/(Ru*T))*c1^(1/5)*c2^(13/10)),
            (c2, -2*A*exp(-Ea/(Ru*T))*c1^(1/5)*c2^(13/10)),
            (c3, A*exp(-Ea/(Ru*T))*c1^(1/5)*c2^(13/10)),
            (c4, 2*A*exp(-Ea/(Ru*T))*c1^(1/5)*c2^(13/10)),
        ],
        "kwargs": {"parameters": [A, Ea, Ru], "inputs": [T], "upper_bound": 30,
                   "allow_laurent": True},
        "expected": [
            "QBee publishes a full polynomialized/quadratized result for this system.",
            "This runner checks that PD can polynomialize the same real benchmark.",
        ],
    })

    cases.append({
        "name": "michaelis_menten_rate",
        "source": "Classical Michaelis-Menten rational rate V*S/(K+S).",
        "url": "https://en.wikipedia.org/wiki/Michaelis%E2%80%93Menten_kinetics",
        "system": [(S, -V*S/(K + S)), (P, V*S/(K + S))],
        "kwargs": {"parameters": [V, K], "upper_bound": 12, "allow_laurent": False},
        "expected": ["No fixed polynomialized output in source; this is a real rational-rate load test."],
    })

    cases.append({
        "name": "hill_activation",
        "source": "Hill equation / Hill function with exponent n.",
        "url": "https://en.wikipedia.org/wiki/Hill_equation_(biochemistry)",
        "system": [(x, alpha*x^n/(K^n + x^n) - beta*x)],
        "kwargs": {"parameters": [alpha, beta, K, n], "upper_bound": 20,
                   "allow_laurent": False},
        "expected": ["No fixed polynomialized output in source; this is a Hill-function load test."],
    })

    cases.append({
        "name": "holling_type_II_predator_prey",
        "source": "Holling type II functional response in predator-prey models.",
        "url": "https://en.wikipedia.org/wiki/Functional_response",
        "system": [
            (x, alpha*x - beta*x*y/(K + x)),
            (y, delta*x*y/(K + x) - gamma*y),
        ],
        "kwargs": {"parameters": [alpha, beta, gamma, delta, K], "upper_bound": 20,
                   "allow_laurent": False},
        "expected": ["No fixed polynomialized output in source; this is a rational ecological model."],
    })

    cases.append({
        "name": "repressilator_hill",
        "source": "Elowitz-Leibler repressilator model structure with Hill repression.",
        "url": "https://en.wikipedia.org/wiki/Repressilator",
        "system": [
            (m1, alpha/(1 + p3^n) - m1),
            (m2, alpha/(1 + p1^n) - m2),
            (m3, alpha/(1 + p2^n) - m3),
            (p1, beta*(m1 - p1)),
            (p2, beta*(m2 - p2)),
            (p3, beta*(m3 - p3)),
        ],
        "kwargs": {"parameters": [alpha, beta, n], "upper_bound": 40,
                   "allow_laurent": False},
        "expected": ["No fixed polynomialized output in source; this is a larger genetic oscillator test."],
    })

    cases.append({
        "name": "goodwin_hill_oscillator",
        "source": "Goodwin oscillator with Hill feedback.",
        "url": "https://en.wikipedia.org/wiki/Goodwin_model_(biology)",
        "system": [
            (x, alpha/(1 + z^n) - beta*x),
            (y, gamma*x - beta*y),
            (z, gamma*y - beta*z),
        ],
        "kwargs": {"parameters": [alpha, beta, gamma, n], "upper_bound": 25,
                   "allow_laurent": False},
        "expected": ["No fixed polynomialized output in source; this is a nonlinear feedback load test."],
    })

    cases.append({
        "name": "arrhenius_power_chain",
        "source": "Arrhenius factor exp(-Ea/(Ru*T)) combined with power-law terms.",
        "url": "https://en.wikipedia.org/wiki/Arrhenius_equation",
        "system": [
            (x, -A*exp(-Ea/(Ru*T))*x^(1/2)*y^(3/2)),
            (y, A*exp(-Ea/(Ru*T))*x^(1/2)*y^(3/2) - beta*y),
            (T, gamma*x - delta*T),
        ],
        "kwargs": {"parameters": [A, Ea, Ru, beta, gamma, delta], "upper_bound": 35,
                   "allow_laurent": True},
        "expected": ["No fixed polynomialized output in source; this is a combustion-style stress test."],
    })

    return cases


def run_pd_internet_systems(output_file="pd_internet_systems_output.txt"):
    output_handle = open(output_file, "w")
    passed = 0
    failed = []
    try:
        _pd_internet_emit("PD polynomialization version: {}".format(PD_POLYNOMIALIZATION_VERSION),
                          output_handle)
        for case in pd_internet_polynomialization_cases():
            _pd_internet_emit("", output_handle)
            _pd_internet_emit("=" * 72, output_handle)
            _pd_internet_emit("RUNNING {}".format(case["name"]), output_handle)
            _pd_internet_emit("SOURCE: {}".format(case["source"]), output_handle)
            _pd_internet_emit("URL: {}".format(case["url"]), output_handle)
            _pd_internet_emit("INPUT:", output_handle)
            _pd_internet_emit(_pd_internet_format_system(case["system"]), output_handle)
            _pd_internet_emit("SOURCE EXPECTED / NOTE:", output_handle)
            for line in case["expected"]:
                _pd_internet_emit("  {}".format(line), output_handle)
            try:
                result = polynomialize(case["system"], **case["kwargs"])
                if not result.is_polynomial():
                    raise AssertionError("Result is not polynomial.")
                passed = passed + 1
                _pd_internet_emit("INTRODUCED:", output_handle)
                _pd_internet_emit("  count = {}".format(len(result.introduced_variables())),
                                  output_handle)
                for w, substitution in result.introduced_variables():
                    _pd_internet_emit("  {} = {}".format(w, substitution), output_handle)
                _pd_internet_emit("OUTPUT:", output_handle)
                for x, rhs in zip(result.state_variables(), result.rhs(True)):
                    _pd_internet_emit("  {}' = {}".format(x, rhs), output_handle)
            except Exception as err:
                failed.append((case["name"], err))
                _pd_internet_emit("FAILED: {}".format(err), output_handle)

        _pd_internet_emit("", output_handle)
        _pd_internet_emit("PD internet systems: {} passed, {} failed, {} total.".format(
            passed, len(failed), len(pd_internet_polynomialization_cases())), output_handle)
        for name, err in failed:
            _pd_internet_emit("FAILED {}: {}".format(name, err), output_handle)
        if len(failed) != 0:
            raise AssertionError("{} internet systems failed.".format(len(failed)))
        return True
    finally:
        output_handle.close()
