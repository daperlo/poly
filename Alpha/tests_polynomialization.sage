###############################
# PD polynomialization tests  #
###############################

_pd_test_loaded = False

for _pd_test_file in [
    'pd.sage',
    'pd/pd.sage',
    '../../pd/pd.sage',
]:
    if not _pd_test_loaded:
        try:
            load(_pd_test_file)
            _pd_test_loaded = True
        except Exception:
            pass

if not _pd_test_loaded:
    raise IOError("Cannot find pd.sage. Run Sage from the project root or from the pd folder.")


def _pd_format_system(system):
    return "\n".join(["  {}' = {}".format(x, rhs) for x, rhs in system])


def _pd_emit(text="", output_handle=None):
    print(text)
    if output_handle is not None:
        output_handle.write(str(text) + "\n")


def _pd_print_case_result(name, system, kwargs, result, status, output_handle=None):
    _pd_emit("", output_handle)
    _pd_emit("=" * 72, output_handle)
    _pd_emit("[{}] {}".format(status, name), output_handle)
    _pd_emit("-" * 72, output_handle)
    _pd_emit("INPUT:", output_handle)
    _pd_emit(_pd_format_system(system), output_handle)
    if kwargs is not None and len(kwargs) != 0:
        _pd_emit("OPTIONS:", output_handle)
        _pd_emit("  {}".format(kwargs), output_handle)
    _pd_emit("INTRODUCED:", output_handle)
    introduced = result.introduced_variables()
    _pd_emit("  count = {}".format(len(introduced)), output_handle)
    if len(introduced) == 0:
        _pd_emit("  <none>", output_handle)
    else:
        for w, substitution in introduced:
            _pd_emit("  {} = {}".format(w, substitution), output_handle)
    _pd_emit("OUTPUT:", output_handle)
    for x, rhs in zip(result.state_variables(), result.rhs(True)):
        _pd_emit("  {}' = {}".format(x, rhs), output_handle)


def _pd_print_case_failure(name, system, kwargs, err, output_handle=None):
    _pd_emit("", output_handle)
    _pd_emit("=" * 72, output_handle)
    _pd_emit("[FAIL] {}".format(name), output_handle)
    _pd_emit("-" * 72, output_handle)
    _pd_emit("INPUT:", output_handle)
    _pd_emit(_pd_format_system(system), output_handle)
    if kwargs is not None and len(kwargs) != 0:
        _pd_emit("OPTIONS:", output_handle)
        _pd_emit("  {}".format(kwargs), output_handle)
    _pd_emit("ERROR:", output_handle)
    _pd_emit("  {}".format(err), output_handle)


def _pd_test_case(name, system, kwargs=None):
    if kwargs is None:
        kwargs = {}
    result = polynomialize(system, **kwargs)
    if not result.is_polynomial():
        raise AssertionError("Case '{}' did not produce a polynomial system.".format(name))

    variables = result.state_variables() + list(result.variables.input)
    for rhs in result.rhs(True):
        if not pd_is_polynomial_expr(rhs, variables, result.variables.laurent):
            raise AssertionError("Case '{}' has non-polynomial rhs: {}".format(name, rhs))
    return result


def pd_polynomialization_test_cases():
    var('x y z u v a b c d t')
    cases = []

    # 20 already-polynomial systems.
    for n in range(1, 21):
        rhs = x^n + n*x + a*y^0 + b
        cases.append(("poly_single_{}".format(n), [(x, rhs)], {"parameters": [a, b], "upper_bound": 0}))

    # 10 Laurent-polynomial systems, QBee-like default.
    for n in range(1, 11):
        rhs = x + x^(-n)
        cases.append(("laurent_default_{}".format(n), [(x, rhs)], {"upper_bound": 0}))

    # 10 ordinary-polynomial conversions of negative powers.
    for n in range(1, 11):
        rhs = x^(-n)
        cases.append(("negative_power_no_laurent_{}".format(n), [(x, rhs)],
                      {"upper_bound": 3, "allow_laurent": False}))

    # 12 exponential systems, including integer multiples of arguments.
    for n in range(1, 13):
        rhs = exp(x) + exp(n*x)
        cases.append(("exp_multiple_{}".format(n), [(x, rhs)], {"upper_bound": 4}))

    # 10 exponential systems with parameters and affine arguments.
    exp_cases = [
        exp(a*x),
        exp(-a*x),
        exp(a*x + b),
        exp(2*a*x),
        exp(a*(x + y)),
        exp(a*x) + exp(2*a*x),
        c*exp(a*x + b),
        exp(a*x - b*y),
        exp(a*x)*exp(b*y),
        exp(a*(x - y)) + exp(2*a*(x - y)),
    ]
    for i, rhs in enumerate(exp_cases):
        if y in _pd_variables(rhs):
            system = [(x, rhs), (y, x + y)]
        else:
            system = [(x, rhs)]
        cases.append(("exp_parametric_{}".format(i), system,
                      {"parameters": [a, b, c], "upper_bound": 6}))

    # 20 trigonometric systems.
    for n in range(1, 11):
        cases.append(("sin_linear_{}".format(n), [(x, sin(n*x))], {"upper_bound": 4}))
        cases.append(("cos_linear_{}".format(n), [(x, cos(n*x))], {"upper_bound": 4}))

    # 10 trigonometric systems with parameters and products.
    trig_cases = [
        sin(a*x),
        cos(a*x),
        x*sin(a*x),
        y*cos(a*x + b*y),
        sin(a*(x + y)),
        cos(a*(x - y)),
        sin(x)*cos(y),
        sin(x + y) + cos(x - y),
        a*sin(b*x)*cos(c*x),
        sin(exp(x)),
    ]
    for i, rhs in enumerate(trig_cases):
        system = [(x, rhs), (y, x - y)] if y in _pd_variables(rhs) else [(x, rhs)]
        cases.append(("trig_parametric_{}".format(i), system,
                      {"parameters": [a, b, c], "upper_bound": 8}))

    # 12 sigmoid and rational-expression systems.
    for n in range(1, 13):
        rhs = 1 / (1 + exp(n*x))
        cases.append(("sigmoid_{}".format(n), [(x, rhs)], {"upper_bound": 5}))

    rational_cases = [
        1 / (a + x),
        1 / (a + x^2),
        1 / (a + exp(x)),
        1 / (a + exp(x) + x),
        x / (a + exp(2*x)),
        1 / (a + sin(x)),
        1 / (a + cos(x)),
        1 / (a + sin(x) + cos(x)),
    ]
    for i, rhs in enumerate(rational_cases):
        cases.append(("rational_{}".format(i), [(x, rhs)],
                      {"parameters": [a], "upper_bound": 8, "allow_laurent": False}))

    # 12 symbolic or fractional power systems.
    power_cases = [
        x^a,
        x^(-a),
        x^(a + 1),
        x^(2*a),
        x^(a/2),
        (x + 1)^(1/2),
        (x + 1)^(3/2),
        (a + x)^(b),
        (a + x^2)^(b),
        x^a + x^(2*a),
        x^(a + b) + x^(2*a + 2*b),
        (x*y)^a,
    ]
    for i, rhs in enumerate(power_cases):
        system = [(x, rhs), (y, x + y)] if y in _pd_variables(rhs) else [(x, rhs)]
        cases.append(("power_{}".format(i), system,
                      {"parameters": [a, b], "upper_bound": 8}))

    # 10 nested elementary-function systems.
    nested_cases = [
        sin(exp(x)),
        cos(exp(x)),
        exp(sin(x)),
        exp(cos(x)),
        sin(exp(2*x)),
        cos(exp(a*x)),
        exp(sin(a*x)),
        sin(1 / (1 + exp(x))),
        exp(1 / (1 + x)),
        sin((x + 1)^(1/2)),
    ]
    for i, rhs in enumerate(nested_cases):
        cases.append(("nested_{}".format(i), [(x, rhs)],
                      {"parameters": [a], "upper_bound": 10}))

    # 10 multidimensional systems.
    multi_cases = [
        [(x, sin(y)), (y, cos(x))],
        [(x, exp(y)), (y, x + y)],
        [(x, sin(x + y)), (y, cos(x - y))],
        [(x, 1 / (1 + exp(y))), (y, x^2 + y)],
        [(x, x^a), (y, y^b)],
        [(x, exp(x) + exp(y)), (y, sin(x))],
        [(x, sin(exp(y))), (y, exp(x))],
        [(x, 1 / (a + x*y)), (y, x - y)],
        [(x, (x + y)^a), (y, x + y)],
        [(x, sin(x)*exp(y)), (y, cos(y)*exp(x))],
    ]
    for i, system in enumerate(multi_cases):
        cases.append(("multi_{}".format(i), system,
                      {"parameters": [a, b], "upper_bound": 10}))

    # 8 systems with input variables. The derivatives u_dot and v_dot are treated as inputs.
    input_cases = [
        sin(x*u) + u,
        cos(x*u) + u^2,
        exp(x*u),
        1 / (1 + exp(x*u)),
        sin(a*x*u),
        exp(a*x + b*u),
        (x + u)^a,
        sin(x*u + v),
    ]
    for i, rhs in enumerate(input_cases):
        inputs = [u, v] if v in _pd_variables(rhs) else [u]
        cases.append(("input_{}".format(i), [(x, rhs)],
                      {"parameters": [a, b], "inputs": inputs, "upper_bound": 10}))

    # 10 additional elementary functions whose derivatives create rational
    # or companion-function terms.
    other_elementary_cases = [
        log(x),
        log(1 + x),
        tan(x),
        tan(a*x),
        sinh(x),
        cosh(x),
        sinh(a*x) + cosh(a*x),
        arctan(x),
        arctan(a*x + b),
        log(1 + exp(x)),
    ]
    for i, rhs in enumerate(other_elementary_cases):
        cases.append(("other_elementary_{}".format(i), [(x, rhs)],
                      {"parameters": [a, b], "upper_bound": 10, "allow_laurent": False}))

    return cases


def run_pd_polynomialization_tests(verbose=False, show_systems=False,
                                   show_failures=True, output_file=None,
                                   case_name=None, start_at=None, stop_after=None):
    cases = pd_polynomialization_test_cases()
    if len(cases) < 100:
        raise AssertionError("Expected at least 100 tests, got {}.".format(len(cases)))

    if case_name is not None:
        cases = [case for case in cases if case[0] == case_name]
    elif start_at is not None:
        filtered_cases = []
        started = False
        for case in cases:
            if case[0] == start_at:
                started = True
            if started:
                filtered_cases.append(case)
            if started and stop_after is not None and case[0] == stop_after:
                break
        cases = filtered_cases

    if len(cases) == 0:
        raise ValueError("No test cases selected.")

    output_handle = None
    if output_file is not None:
        output_handle = open(output_file, "w")

    passed = 0
    failed = []
    try:
        try:
            _pd_emit("PD polynomialization version: {}".format(PD_POLYNOMIALIZATION_VERSION),
                     output_handle)
        except Exception:
            _pd_emit("PD polynomialization version: <unknown>", output_handle)
        for name, system, kwargs in cases:
            try:
                if show_systems:
                    _pd_emit("", output_handle)
                    _pd_emit("RUNNING {}".format(name), output_handle)
                result = _pd_test_case(name, system, kwargs)
                passed = passed + 1
                if show_systems:
                    _pd_print_case_result(name, system, kwargs, result, "OK", output_handle)
                elif verbose:
                    _pd_emit("[OK] {}: {} variables, {} introduced".format(
                        name, len(result.state_variables()), len(result.generated_variables())),
                        output_handle)
            except Exception as err:
                failed.append((name, err))
                if show_systems or show_failures:
                    _pd_print_case_failure(name, system, kwargs, err, output_handle)
                elif verbose:
                    _pd_emit("[FAIL] {}: {}".format(name, err), output_handle)

        _pd_emit("PD polynomialization tests: {} passed, {} failed, {} total.".format(
            passed, len(failed), len(cases)), output_handle)
        if len(failed) != 0:
            for name, err in failed:
                _pd_emit("FAILED {}: {}".format(name, err), output_handle)
            raise AssertionError("{} polynomialization tests failed.".format(len(failed)))
        return True
    finally:
        if output_handle is not None:
            output_handle.close()


def pd_run_tests():
    return run_pd_polynomialization_tests(verbose=False, show_systems=False)


def pd_show_tests():
    return run_pd_polynomialization_tests(show_systems=True)


def pd_show_tests_to_file(filename="pd_polynomialization_output.txt"):
    return run_pd_polynomialization_tests(show_systems=True, output_file=filename)


def pd_show_one_test(case_name, filename=None, trace=False):
    cases = pd_polynomialization_test_cases()
    selected = [case for case in cases if case[0] == case_name]
    if len(selected) == 0:
        raise ValueError("No test case named {}.".format(case_name))
    name, system, kwargs = selected[0]
    kwargs = dict(kwargs)
    if trace:
        kwargs["trace"] = True

    output_handle = None
    if filename is not None:
        output_handle = open(filename, "w")
    try:
        _pd_emit("PD polynomialization version: {}".format(PD_POLYNOMIALIZATION_VERSION),
                 output_handle)
        _pd_emit("RUNNING {}".format(name), output_handle)
        result = _pd_test_case(name, system, kwargs)
        _pd_print_case_result(name, system, kwargs, result, "OK", output_handle)
        return True
    except Exception as err:
        _pd_print_case_failure(name, system, kwargs, err, output_handle)
        raise
    finally:
        if output_handle is not None:
            output_handle.close()
