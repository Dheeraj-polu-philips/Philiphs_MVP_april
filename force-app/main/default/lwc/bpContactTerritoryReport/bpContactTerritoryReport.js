import { LightningElement, track } from 'lwc';
import getRows from '@salesforce/apex/BP_ContactTerritoryReportController.getRows';

export default class BpContactTerritoryReport extends LightningElement {
    // Filters and state
    //@track searchText = '';
    //@track territoryFilter = '';
    @track loading = false;
    @track error = false;
    @track errorMessage = '';
    @track showReport = false;
    @track showNoDataMessage = false;
    // Data and view state
    allRows = [];
    @track pagedRows = [];
    pageSize = 50;
    pageIndex = 0;

    // Sorting
    @track sortedBy = 'contactName';
    @track sortedDirection = 'asc';

    // Columns for lightning-datatable
    columns = [
        {
            label: 'Contact',
            fieldName: 'contactUrl',
            type: 'url',
            sortable: true,
            typeAttributes: { label: { fieldName: 'contactName' }, target: '_blank' }
        },
        { label: 'Marketing Opt In', fieldName: 'marketingOptIn', type: 'boolean', sortable: true },
        { label: 'Opt In Date', fieldName: 'optInDate', type: 'date-locale', 
                                        typeAttributes: {year: 'numeric', month: 'short', day: '2-digit'}, sortable: true },
        { label: 'Subscription Requested Date', fieldName: 'subRequestDate', type: 'date-locale',
                                                typeAttributes: {year: 'numeric', month: 'short', day: '2-digit'},sortable: true},
        {
            label: 'Account',
            fieldName: 'accountUrl',
            type: 'url',
            sortable: true,
            typeAttributes: { label: { fieldName: 'accountName' }, target: '_blank' }
        },
        { label: 'Territory', fieldName: 'territoryName', type: 'text', sortable: true },
        { label: 'Sales Rep ', fieldName: 'territoryUserName', type: 'text', sortable: true },
        { label: 'Role', fieldName: 'territoryUserRole', type: 'text', sortable: true }
    ];

    connectedCallback() {
        this.refresh();
    }

    // Computed UI helpers
    get totalCount() {
        return this.allRows.length;
    }
    get startRecord() {
        return this.totalCount === 0 ? 0 : this.pageIndex * this.pageSize + 1;
    }
    get endRecord() {
        const end = (this.pageIndex + 1) * this.pageSize;
        return end > this.totalCount ? this.totalCount : end;
    }
    get isPrevDisabled() {
        return this.pageIndex <= 0;
    }
    get isNextDisabled() {
        return (this.pageIndex + 1) * this.pageSize >= this.totalCount;
    }
    get isExportDisabled() {
        return !this.allRows || this.allRows.length === 0;
    }

    // Event handlers
    /*handleSearchChange(event) {
        this.searchText = event.target.value || '';
    } 
    handleTerritoryChange(event) {
        this.territoryFilter = event.target.value || '';
    } */

    handleRefresh() {
        this.pageIndex = 0;
        this.refresh();
    }

    handlePrev() {
        if (this.pageIndex > 0) {
            this.pageIndex--;
            this.calculatePage();
        }
    }
    handleNext() {
        if (!this.isNextDisabled) {
            this.pageIndex++;
            this.calculatePage();
        }
    }

    handleSort(event) {
        const { fieldName, sortDirection } = event.detail;
        this.sortedBy = fieldName;
        this.sortedDirection = sortDirection;
        this.applySort();
        this.calculatePage();
    }

    // Data loading
    async refresh() {
        this.loading = true;
        this.error = false;
        this.errorMessage = '';
        try {
            const result = await getRows({
               // searchText: this.searchText,
               // accountId: null,
               // territoryName: this.territoryFilter,
                limitSize: this.pageSize,
                offsetSize: this.pageIndex * this.pageSize
            });

            // Normalize and add computed fields for links and row keys
            const rows = (result || []).map((r, idx) => {
                const contactUrl = r.contactId ? '/' + r.contactId : null;
                const accountUrl = r.accountId ? '/' + r.accountId : null;

                // rowKey must be unique even if the same contact has multiple territory users
                const keyParts = [
                    r.contactId || 'noc',
                    r.accountId || 'noa',
                    r.territory2Id || 'not2',
                    r.territoryUserId || 'nou'
                ];
                return {
                    rowKey: keyParts.join('-') + '-' + idx,
                    contactId: r.contactId,
                    contactName: r.contactName,
                    marketingOptIn: r.marketingOptIn,
                    optInDate: r.optInDate,
                    subRequestDate: r.subRequestDate,
                    accountId: r.accountId,
                    accountName: r.accountName,
                    territory2Id: r.territory2Id,
                    territoryName: r.territoryName,
                    territoryUserId: r.territoryUserId,
                    territoryUserName: r.territoryUserName,
                    territoryUserRole: r.territoryUserRole,
                    contactUrl,
                    accountUrl
                };
            });

            this.allRows = rows;
            
            if(this.allRows.length > 0){
                //this.showReport = true;
                this.applySort();
                this.calculatePage();
            }else{
                this.showNoDataMessage = true;
            }
        } catch (e) {
            this.error = true;
            this.errorMessage = this.extractMessage(e);
            this.allRows = [];
            this.pagedRows = [];
        } finally {
            this.loading = false;
        }
    }

    applySort() {
        const fld = this.sortedBy;
        const dir = this.sortedDirection === 'desc' ? -1 : 1;
        const data = [...this.allRows];
        data.sort((a, b) => {
            let va = a[fld];
            let vb = b[fld];

            // Normalize for undefined/null and case-insensitive compare for strings
            if (va === undefined || va === null) va = '';
            if (vb === undefined || vb === null) vb = '';
            if (typeof va === 'string' && typeof vb === 'string') {
                va = va.toLowerCase();
                vb = vb.toLowerCase();
            }
            if (va > vb) return dir;
            if (va < vb) return -dir;
            return 0;
        });
        this.allRows = data;
    }

    calculatePage() {
        const start = this.pageIndex * this.pageSize;
        const end = start + this.pageSize;
        this.pagedRows = this.allRows.slice(start, end);
    }

    handleExport() {
        console.log('Exporting...');
        
        if (!this.allRows && this.allRows.length === 0) return;
        const headers = [
            'Contact Name',
            'Marketing Opt In',
            'Marketing Opt In Date',
            'Subscription Requested Date',
            'Account Name',
            'Territory',
            'Sales Rep',
            'Role'
        ];
        const lines = [headers.join(',')];

        this.allRows.forEach(r => {
            const row = [
                r.contactName || '',
                r.marketingOptIn || '',
                r.optInDate || '',
                r.subRequestDate || '',
                r.accountName || '',
                r.territoryName || '',
                r.territoryUserName || '',
                r.territoryUserRole || ''
            ].map(this.csvEscape);
            lines.push(row.join(','));
        });

        const csv = lines.join('\n');
        this.downloadCsv(csv, 'Contact_Territory_Report.csv');

    }

    csvEscape(value) {
        console.log('csvEscape---');
        
        const v = value === null || value === undefined ? '' : String(value);
        if (/[",\n]/.test(v)) {
            return '"' + v.replace(/"/g, '""') + '"';
        }
        return v;
    }

    downloadCsv(csvContent, filename) {
        console.log('Inside downloadCsv--');
        
        /*const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
        const link = document.createElement('a');
        if (link.download !== undefined) {
            const url = URL.createObjectURL(blob);
            link.setAttribute('href', url);
            link.setAttribute('download', filename);
            link.style.visibility = 'hidden';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        } */

         let downloadElement = document.createElement('a');
 
        // This  encodeURI encodes special characters, except: , / ? : @ & = + $ # (Use encodeURIComponent() to encode these characters).
        downloadElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvContent);
        downloadElement.target = '_self';
        // CSV File Name
        //downloadElement.download = 'Contact Data.csv';
        downloadElement.download = filename;
        // below statement is required if you are using firefox browser
        document.body.appendChild(downloadElement);
        // click() Javascript function to download CSV file
        downloadElement.click();
    }

    extractMessage(e) {
        if (!e) return 'Unknown error';
        if (Array.isArray(e.body)) {
            return e.body.map(err => err.message).join(', ');
        } else if (e.body && typeof e.body.message === 'string') {
            return e.body.message;
        } else if (typeof e.message === 'string') {
            return e.message;
        }
        return 'Unknown error';
    }

    handleShowReport() {
        this.showReport = true;
    }

    hideModalBox() {
        this.showReport = false;
        }
}