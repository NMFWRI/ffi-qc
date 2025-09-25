import streamlit as st
import os
from parser.xml import FFIFile
from qc.logic import QCLogic



@st.cache_data
def read_data(file_name):
    data_path = './data/'
    # file = '12.16_UpperMora_adminexport_01.06.25_QCedEY.xml'

    file_path = os.path.join(data_path, file_name)
    with open(file_path, 'r') as f:
        ffi_data = FFIFile(f)

    ffi_data.extract()
    ffi_data.transform(pivot_only=True)

    return ffi_data


@st.cache_data
def run_qc(_ffi_file, qc_param):
    qc_test = QCLogic(_ffi_file)
    if qc_param == 'trees':
        return qc_test.trees_qc()


def update_df_on_event_date(selection):

    temp = st.session_state.qc_frame

    if len(selection) > 1:
        min_date, max_date = selection
        new_temp = temp.loc[temp['SampleEvent_Date'] >= min_date & temp['SampleEvent_Date'] <= max_date]
    else:
        new_temp = temp.loc[temp['SampleEvent_Date'] == selection]

    st.session_state.view_frame = new_temp
    st.session_state.frame_update = True


ffi = read_data('12.16_UpperMora_WalkerFlats_AdminExport_07.21.25.xml')
if 'qc_frame' not in st.session_state:
    st.session_state.qc_frame = run_qc(ffi, 'trees')
    st.session_state.view_frame = st.session_state.qc_frame
if 'first_render' not in st.session_state:
    st.session_state.first_render = True

# selection = st.selectbox('Select Event Dates', st.session_state.qc_frame['SampleEvent_Date'].unique(), key='date_select')
selection = st.date_input('Select Event Dates',
                          value=[],
                          min_value=st.session_state.qc_frame['SampleEvent_Date'].min(),
                          max_value=st.session_state.qc_frame['SampleEvent_Date'].max())
if selection and not st.session_state.first_render:
    update_df_on_event_date(selection)

st.dataframe(st.session_state.view_frame)
st.session_state.first_render = False

# st.write("hello world!!")
