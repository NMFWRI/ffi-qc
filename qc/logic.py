import os
import pandas as pd
import duckdb
from parser.functions import string_sql
from openpyxl import Workbook


class QCLogic:

    def __init__(self, ffi_file):
        if self._verify(ffi_file.get_data_map()):
            self.data_map = ffi_file.get_data_map()
            self.name = ffi_file.file
            self.checked_tables = []
            self.failed_rows = {}

    @staticmethod
    def _verify(data_map):

        csv = './extra/CheckTables.csv'
        csv_df = pd.read_csv(csv)
        table_list = list(csv_df.iloc[:, 0])
        key_list = list(data_map.keys())
        absent_tables = []

        for table in table_list:
            if table not in key_list:
                absent_tables.append(table)

        if len(absent_tables) > 0:
            table_str = ', '.join(absent_tables)
            raise KeyError(f'{table_str} tables are not in the provided data map')

        return True

    @staticmethod
    def qc_tables(table_map, query_file):

        sql_path = os.path.join('./sql/', query_file)
        conn = duckdb.connect(database=':memory:')
        for table_name in table_map.keys():
            conn.register(table_name, table_map[table_name])

        sql = string_sql(sql_path)
        conn.execute(sql)
        df = conn.fetchdf()

        df['Errors'] = df['Errors'].str.rstrip(', ')
        df.dropna(axis=0, subset=['Errors'], inplace=True)
        df = df.loc[df['Errors'] != '']

        col = df.pop('Errors')
        df.insert(0, 'Errors', col)

        return df

    def filter_event(self, event_id):
        events = self.data_map['SampleEvent']
        filtered = events.loc[events['EventID'] == event_id]
        self.data_map['SampleEvent'] = filtered

    def qc_all(self):

        self.failed_rows['initials'] = self.initials_qc()
        self.failed_rows['trees_sample'] = self.trees_samp_qc()
        self.failed_rows['trees'] = self.trees_qc()
        self.failed_rows['saplings'] = self.sapling_qc()
        self.failed_rows['seedlings'] = self.seedling_qc()
        self.failed_rows['litter'] = self.fuels_litter_qc()
        self.failed_rows['veg_fuels'] = self.fuels_veg_qc()
        self.failed_rows['fine_fuels'] = self.fuels_fine_qc()
        self.failed_rows['cwd_fuels'] = self.fuels_cwd_qc()
        self.failed_rows['ground_cover'] = self.ground_cover_qc()
        self.failed_rows['canopy'] = self.canopy_qc()

    def summary(self, out_file):

        wb = Workbook()
        wb.save(out_file)

        if len(self.failed_rows) > 0:
            for table in self.failed_rows.keys():
                df = self.failed_rows[table]
                counts = (
                    df['Errors']
                    .str.split(',')
                    .explode()
                    .str.strip()
                    .value_counts()
                )
                with pd.ExcelWriter(out_file, engine='openpyxl', mode='a') as writer:
                    counts.to_excel(writer, sheet_name=table)

    def to_files(self, out_file):
        wb = Workbook()
        wb.save(out_file)

        if len(self.failed_rows) > 0:
            for table in self.failed_rows.keys():
                df = self.failed_rows[table]

                with pd.ExcelWriter(out_file, engine='openpyxl', mode='a') as writer:
                    df.to_excel(writer, sheet_name=table)

    def initials_qc(self):
        tree = self.data_map['Trees_Individuals_Sample']
        if 'EntryTeam' not in tree.columns:
            tree['EntryTeam'] = pd.NA

        sql_file = 'initials.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'tree': tree,
            'sap': self.data_map['Trees_Saplings_DiameterClass_Sample'],
            'seed': self.data_map['Trees_Seedlings_HeightClass_Sample'],
            'canopy': self.data_map['Canopy_Densiometer_Sample']
        }

        return self.qc_tables(table_map, sql_file)

    def trees_samp_qc(self):

        sql_file = 'trees_sample.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'tree_sample': self.data_map['Trees_Individuals_Sample']
        }

        return self.qc_tables(table_map, sql_file)

    def trees_qc(self):

        tree_attr = self.data_map['Trees_Individuals_Attribute']

        # Pandas seems to have trouble interpreting data types of decimal values??
        tree_attr['DBH'] = tree_attr['DBH'].astype('float')
        tree_attr['Ht'] = tree_attr['Ht'].astype('float')
        tree_attr['LiCrBHt'] = tree_attr['LiCrBHt'].astype('float')

        tree_attr['NuLiStems'] = tree_attr['NuLiStems'].astype('float')
        tree_attr['NuDeStems'] = tree_attr['NuDeStems'].astype('float')

        # Because sometimes the columns just aren't there
        if 'DecayCl' not in tree_attr.columns:
            tree_attr['DecayCl'] = pd.NA
        if 'DamCd1' not in tree_attr.columns:
            tree_attr['DamCd1'] = pd.NA
        if 'DamSev1' not in tree_attr.columns:
            tree_attr['DamSev1'] = pd.NA
        if 'DamCd2' not in tree_attr.columns:
            tree_attr['DamCd2'] = pd.NA
        if 'DamSev2' not in tree_attr.columns:
            tree_attr['DamSev2'] = pd.NA
        if 'DamCd3' not in tree_attr.columns:
            tree_attr['DamCd3'] = pd.NA
        if 'DamSev3' not in tree_attr.columns:
            tree_attr['DamSev3'] = pd.NA
        if 'DamCd4' not in tree_attr.columns:
            tree_attr['DamCd4'] = pd.NA
        if 'DamSev4' not in tree_attr.columns:
            tree_attr['DamSev4'] = pd.NA
        if 'DamCd5' not in tree_attr.columns:
            tree_attr['DamCd5'] = pd.NA
        if 'DamSev5' not in tree_attr.columns:
            tree_attr['DamSev5'] = pd.NA
        if 'ScorchHt' not in tree_attr.columns:
            tree_attr['ScorchHt'] = pd.NA
        if 'DRC' not in tree_attr.columns:
            tree_attr['DRC'] = pd.NA
        if 'Comment' not in tree_attr.columns:
            tree_attr['Comment'] = pd.NA

        sql_file = 'trees_indv.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'tree_attr': tree_attr,
            'dam_codes': self.data_map['LUDamageCode']
        }

        return self.qc_tables(table_map, sql_file)

    def sapling_qc(self):

        sap_attr = self.data_map['Trees_Saplings_DiameterClass_Attribute']
        if 'Comment' not in sap_attr.columns:
            sap_attr['Comment'] = pd.NA

        sql_file = 'saplings.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'sap_attr': sap_attr,
            'sap_samp': self.data_map['Trees_Saplings_DiameterClass_Sample']
        }

        trees = self.qc_tables(table_map, sql_file)

        return trees

    def seedling_qc(self):

        seed_attr = self.data_map['Trees_Seedlings_HeightClass_Attribute']
        if 'Comment' not in seed_attr.columns:
            seed_attr['Comment'] = pd.NA

        sql_file = 'seedlings.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'seed_attr': seed_attr,
            'seed_samp': self.data_map['Trees_Seedlings_HeightClass_Sample']
        }

        return self.qc_tables(table_map, sql_file)

    def fuels_litter_qc(self):

        fuel_attr = self.data_map['SurfaceFuels_Duff_Litter_Attribute']
        fuel_attr['LittDep'] = fuel_attr['LittDep'].astype('float')
        fuel_attr['DuffDep'] = fuel_attr['DuffDep'].astype('float')
        fuel_attr['SampLoc'] = fuel_attr['SampLoc'].astype('float')

        if 'Comment' not in fuel_attr.columns:
            fuel_attr['Comment'] = pd.NA

        sql_file = 'fuels_litter.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'fuel_attr': fuel_attr
        }

        return self.qc_tables(table_map, sql_file)

    def fuels_veg_qc(self):

        fuel_attr = self.data_map['SurfaceFuels_Vegetation_Attribute']
        fuel_attr['Cover'] = fuel_attr['Cover'].astype('float')
        fuel_attr['Height'] = fuel_attr['Height'].astype('float')
        fuel_attr['SampLoc'] = fuel_attr['SampLoc'].astype('float')

        if 'Comment' not in fuel_attr.columns:
            fuel_attr['Comment'] = pd.NA

        sql_file = 'fuels_veg.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'fuel_attr': fuel_attr,
            'fuel_samp': self.data_map['SurfaceFuels_Vegetation_Sample']
        }

        return self.qc_tables(table_map, sql_file)

    def fuels_fine_qc(self):

        fuel_attr = self.data_map['SurfaceFuels_Fine_Attribute']
        fuel_samp = self.data_map['SurfaceFuels_Fine_Sample']

        fuel_samp['OneHrTranLen'] = fuel_samp['OneHrTranLen'].astype('float')
        fuel_samp['TenHrTranLen'] = fuel_samp['TenHrTranLen'].astype('float')
        fuel_samp['HunHrTranLen'] = fuel_samp['HunHrTranLen'].astype('float')

        fuel_attr['OneHr'] = fuel_attr['OneHr'].astype('float')
        fuel_attr['TenHr'] = fuel_attr['TenHr'].astype('float')
        fuel_attr['HunHr'] = fuel_attr['HunHr'].astype('float')

        if 'Comment' not in fuel_attr.columns:
            fuel_attr['Comment'] = pd.NA

        sql_file = 'fuels_fine.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'fuel_attr': fuel_attr,
            'fuel_samp': fuel_samp
        }

        return self.qc_tables(table_map, sql_file)

    def fuels_cwd_qc(self):
        fuel_attr = self.data_map['SurfaceFuels_1000Hr_Attribute']
        fuel_samp = self.data_map['SurfaceFuels_1000Hr_Sample']

        fuel_samp['TranLen'] = fuel_samp['TranLen'].astype('float')

        fuel_attr['Dia'] = fuel_attr['Dia'].astype('float')

        if 'Comment' not in fuel_attr.columns:
            fuel_attr['Comment'] = pd.NA

        sql_file = 'fuels_cwd.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'fuel_attr': fuel_attr,
            'fuel_samp': fuel_samp
        }

        return self.qc_tables(table_map, sql_file)

    def ground_cover_qc(self):

        ground_attr = self.data_map['GroundCoverSmallPlot_Attribute']
        ground_attr['PlantBasal'] = ground_attr['PlantBasal'].astype('float')
        ground_attr['Bole'] = ground_attr['Bole'].astype('float')
        ground_attr['Litter'] = ground_attr['Litter'].astype('float')
        ground_attr['BareSoil'] = ground_attr['BareSoil'].astype('float')
        ground_attr['Rock'] = ground_attr['Rock'].astype('float')
        ground_attr['Gravel'] = ground_attr['Gravel'].astype('float')

        if 'Comment' not in ground_attr.columns:
            ground_attr['Comment'] = pd.NA

        sql_file = 'ground_cover.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'ground_attr': ground_attr
        }

        return self.qc_tables(table_map, sql_file)

    def canopy_qc(self):

        canopy_attr = self.data_map['Canopy_Densiometer_Attribute']
        canopy_attr['DenN'] = canopy_attr['DenN'].astype('float')
        canopy_attr['DenE'] = canopy_attr['DenE'].astype('float')
        canopy_attr['DenS'] = canopy_attr['DenS'].astype('float')
        canopy_attr['DenW'] = canopy_attr['DenW'].astype('float')

        if 'Comment' not in canopy_attr.columns:
            canopy_attr['Comment'] = pd.NA

        sql_file = 'canopy_densio.sql'
        table_map = {
            'event': self.data_map['SampleEvent'],
            'plot': self.data_map['MacroPlot'],
            'canopy_attr': canopy_attr
        }

        return self.qc_tables(table_map, sql_file)



