################################
# Run PD tests and save output #
################################

_pd_run_tests_loaded = False

for _pd_run_tests_file in [
    'tests_polynomialization.sage',
    'pd/tests_polynomialization.sage',
    '../../pd/tests_polynomialization.sage',
]:
    if not _pd_run_tests_loaded:
        try:
            load(_pd_run_tests_file)
            _pd_run_tests_loaded = True
        except Exception:
            pass

if not _pd_run_tests_loaded:
    raise IOError("Cannot find tests_polynomialization.sage. Run Sage from the project root or from the pd folder.")

pd_show_tests_to_file("pd_polynomialization_output.txt")
