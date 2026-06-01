/**
 * @description       : Implements a custom data table using a custom combobox to display picklists within the table
 * @author            : rasmus.josefsen@accenture.com
 * @group             : 
 * @last modified on  : 24-04-2023
 * @last modified by  : rasmus.josefsen@accenture.com
**/
import lightningDatatable from 'lightning/datatable'; 
import comboBoxBase from './comboBoxBase.html';
import comboBoxBaseEdit from './comboBoxBaseEdit.html';

export default class DatatablePicklist extends lightningDatatable {
    static customTypes = {
        customComboBox: {
            template: comboBoxBase,
            editTemplate: comboBoxBaseEdit,
            standardCellLayout: true, 
            typeAttributes: ['label', 'value', 'placeholder', 'options']
        }
    }
}