import streamlit as st
from parser.xml import FFIFile
from qc.logic import QCLogic


def read_ffi():
    if st.session_state.ffi_file is not None:
        st.session_state.ffi_file.extract()
        st.session_state.ffi_file.transform(pivot_only=True)


def qc_ffi():
    if st.session_state.ffi_file is not None:
        st.session_state.qc = QCLogic(st.session_state.ffi_file)
        if len(st.session_state.ffi_file.get_data_map()) > 0:
            st.session_state.check_map = {'Initials': st.session_state.qc.initials_qc(),
                                          'Tree Sample': st.session_state.qc.trees_samp_qc(),
                                          'Trees - Individuals': st.session_state.qc.trees_qc(),
                                          'Trees - Saplings': st.session_state.qc.sapling_qc(),
                                          'Trees - Seedlings': st.session_state.qc.seedling_qc(),
                                          'Fuels - Litter': st.session_state.qc.fuels_litter_qc(),
                                          'Fuels - Veg': st.session_state.qc.fuels_veg_qc(),
                                          'Fuels - Fine': st.session_state.qc.fuels_fine_qc(),
                                          'Fuels - 1000Hr': st.session_state.qc.fuels_cwd_qc(),
                                          'Ground Cover': st.session_state.qc.ground_cover_qc(),
                                          'Canopy Cover': st.session_state.qc.canopy_qc()}


def read_and_qc():
    if st.session_state.ffi_file is not None:
        read_ffi()
        qc_ffi()


def data_page(name, table):
    info_check = ''
    match name:
        case 'Initials':
            info_check = """
            - Missing personnel initials
            """
        case 'Tree Sample':
            info_check = """
            - Incorrect Macroplot size\n
            - Incorrect Snag Plot size\n
            - Incorrect Breakpoint diameter\n
            """
        case 'Trees - Individuals':
            info_check = """
            - DBH less than 0.1 (from DRC conversion)\n
            - Missing DBH\n
            - Missing height\n
            - Missing species\n
            - Tree status is live, LCBH is missing\n
            - Tree status is dead, LCBH is present\n
            - Tree status is live, no live stems\n
            - Tree status is dead, has live stems\n
            - Tree status is sick, but missing both damage codes and comments\n
            - Tree status is dead and monitoring date is 2025 or later, but missing a decay class\n
            - Tree status uses an outdated code ("H" or "U")\n
            - Height is below 4.5 ft\n
            - LCBH height exceeds tree height\n
            - PIED height exceeds 50 ft\n
            - QU** height exceeds 30 ft\n
            - Any height exceeds 150 ft\n
            - JUSC height exceeds 35 ft\n
            - JUMO height exceeds 30 ft\n
            - JUDE height exceeds 55 ft\n
            - Height exceeds 50 ft & DBH is below 6 in\n
            - Char or scorch height exceeds tree height\n
            - Char height exceeds scorch height\n
            - Subplot fraction does not equal 1\n
            - Damage code is not a listed code (including typos)\n
            - DRC entered with no DBH entered\n
            - DRC entered for species other than JUXX, QUXX, or PIED\n
            - DRC entered for multiple stems, but no comments with individual DRC values\n
            - Damage code recorded without severity, char/scorch height/ or comments\n
            - Tree Tag number present only once but DBH <1 and DRC field absent\n
            - Tree Tag number present only once but total stems exceed 1, with either DRC or comments field empty\n
            """
        case 'Trees - Saplings':
            info_check = """
            - Incorrect Macroplot size\n
            - Duplicate size class / status / species counts\n
            - Blank sapling status\n
            """
        case 'Trees - Seedlings':
            info_check = """
            - Incorrect microplot size
            - Duplicate size class / status / species counts\n
            - Blank seedling status\n
            """
        case 'Fuels - Litter':
            info_check = """
            - Sample location is not 45 or 75, and there is no offset\n
            - Litter or duff depth exceeds 8 in\n
            - Litter or duff depth not entered\n
            """
        case 'Fuels - Veg':
            info_check = """
            - Cover and height both entered as zero\n
            - Sample location not 45 or 75, Offset FALSE\n
            - Missing height when cover > 0\n
            - Missing percent cover\n
            - Cover not entered as 0, 0.5, 3, 10, 20, 30, 40, 50, 60, 70, 80, 90\n
            """
        case 'Fuels - Fine':
            info_check = """
            - 1 Hr transect length not entered as 6\n
            - 10 Hr transect length not entered as 6\n
            - 100 Hr transect length not entered as 35\n
            - Count of 1 or 10 hr fuels greater than 100\n
            - Count of 100 hr fuels greater than 50\n
            """
        case 'Fuels - 1000Hr':
            info_check = """
            - 1000 Hr transect length not entered as 60\n
            - 1000 Hr fuel diameter < 3"\n
            """
        case 'Ground Cover':
            info_check = """
            - Ground cover elements do not sum to 100
            """
        case 'Canopy Cover':
            info_check = """
            - Any measurement exceeds 24 (when 24 squares are selected)\n
            - Any measurement exceeds 96 (when 96 dots are selected)\n
            - Canopy is not listed as "closed"\n
            """

    st.title(name)
    st.header('Checks for the following errors:')
    st.write(info_check)
    st.dataframe(table)



# Put this back later
# if 'button_disabled' not in st.session_state:
#     st.session_state['button_disabled'] = True

if 'ffi_file' not in st.session_state:
    st.session_state['ffi_file'] = None
if 'qc' not in st.session_state:
    st.session_state['qc'] = None
if 'check_map' not in st.session_state:
    st.session_state['check_map'] = None


st.title('Quality Control for FFI Data')
mode_select = st.selectbox("Please select a source to QC",
                           ['Admin Export file', 'Database'],
                           index=None,
                           placeholder="Select a data source")
if mode_select:
    if mode_select == 'Admin Export file':
        file_selection = st.file_uploader('Please select a XML file to QC...')
        submit_file = st.button('QC file', on_click=read_and_qc)

        if file_selection:
            st.write(file_selection)
            st.session_state.ffi_file = FFIFile(file_selection)

            if 'check_map' in st.session_state:
                if st.session_state.check_map is not None and len(st.session_state.check_map) > 0:
                    sel = 'Trees - Individuals'
                    t = st.session_state.check_map[sel]
                    st.navigation([st.Page(data_page(sel, t), title=sel)])



    elif mode_select == 'Database':
        st.write('You did something!')
