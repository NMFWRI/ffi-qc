import os
import logging
from parser.xml import FFIFile
from qc.logic import QCLogic


def main():
    # Make sure you have a data/ directory in the main directory for this project before running.
    data_path = 'data'
    base_path = os.getcwd()
    path = os.path.join(base_path, data_path)

    if not os.path.isdir(processed := os.path.join(path, 'processed')):
        os.mkdir(processed)

    xml_files = [f for f in os.scandir(path)
                 if f.is_file()
                 and '.xml' in f.path]

    for export in xml_files:

        file = export.path
        print(f"Processing {export.name}")
        logging.info(f"Reading in {export.name}")

        ffi_data = FFIFile(export)
        ffi_data.extract()
        ffi_data.transform(pivot_only=True)

        qc_test = QCLogic(ffi_data)
        results = qc_test.initials_qc()
        results = qc_test.trees_samp_qc()
        results = qc_test.trees_qc()
        results = qc_test.sapling_qc()
        results = qc_test.seedling_qc()
        results = qc_test.fuels_litter_qc()
        results = qc_test.fuels_veg_qc()
        results = qc_test.fuels_fine_qc()
        results = qc_test.fuels_cwd_qc()
        results = qc_test.ground_cover_qc()
        results = qc_test.canopy_qc()
        # print(results)
        summary_file = f'data/summary_{qc_test.name}.xlsx'
        qc_file = f'data/qc_all_{qc_test.name}.xlsx'

        qc_test.qc_all()
        qc_test.summary(summary_file)
        qc_test.to_files(qc_file)


if __name__ == '__main__':
    main()


