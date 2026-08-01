################
# PD package   #
################

_pd_loaded = False

for _pd_file in [
    'polynomialization.sage',
    'pd/polynomialization.sage',
    '../../pd/polynomialization.sage',
]:
    if not _pd_loaded:
        try:
            load(_pd_file)
            _pd_loaded = True
        except Exception:
            pass

if not _pd_loaded:
    raise IOError("Cannot find polynomialization.sage. Run Sage from the project root or from the pd folder.")
