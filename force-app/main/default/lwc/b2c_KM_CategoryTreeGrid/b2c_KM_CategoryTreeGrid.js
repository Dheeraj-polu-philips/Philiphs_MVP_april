/***************************************************************************************************************************
Name: b2c_KM_CategoryTreeGrid
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display Data categories in tree view on Knowledge article page.
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       19/03/2025      Initial Creation (US-3664245)
 
***************************************************************************************************************************/

import { LightningElement, track, api, wire } from 'lwc';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { refreshApex } from '@salesforce/apex';
import getArticleData from '@salesforce/apex/B2C_KM_DataCategories.getArticleData';
import getSelectedCategories from '@salesforce/apex/B2C_KM_DataCategories.getSelectedCategories';
import updateB2CDataCategories from '@salesforce/apex/B2C_KM_DataCategories.updateB2CDataCategories';

export default class B2c_KM_CategoryTreeGrid extends LightningElement {
    @api recordId;  
    @track data = []; 
    @track filteredData = [];  
    @track selectedCategoryIds = []; 
    @track categoriesTree = [];
    @track columns = [
        { label: 'Category Name', fieldName: 'name', type: 'text' },
    ];
    searchQuery = '';   
    isModalOpen = false;  
    originalSelectedCategoryIds = []; 
    @track categoryMap = new Map(); 
    @track expandedRows = []; 
    @track pillSelectedRows = [];
    @track selectedRowsBackup = [];
    @track gridExpandedRows = [];
    rowSelected = false;
    @track selectedIdsCopy = []; 
    error;
    status;
    isMaster;
    disableButton = true;
    isCollapsing = false;
    clickedCollapsedAll = false;
    @track minimizedRows = [];
    @track selectedMinimizedRows = [];
    @track activeSections = [];
    showExpandAll = true;
    disableExpandAllButton = true;
    @track pillSelectedRowsBackUp = [];
    
    connectedCallback() {
        this.fetchSelectedArticleData();
        this.fetchArticleData();
    }

    fetchArticleData() {
        getArticleData({ articleId: this.recordId })
            .then(data => {
                this.processCategories(data);
            })
            .catch(error => {
                console.error('Error fetching article data - fetchArticleData:'+ JSON.stringify(error));
            });
    }

    fetchSelectedArticleData() {
        getSelectedCategories({ articleId: this.recordId })
            .then(data => {
                this.disableButton = data.disableButton;
                this.pillSelectedRows = data.dtCatList.map(res=>{
                    return {...res, id:res.Id, name:res.Name}
                });
            })
            .catch(error => {
                console.error('Error fetching article data - fetchSelectedArticleData:'+ JSON.stringify(error));
            });
    }

    // Process categories and selected category IDs
    processCategories(data) {
        if (!data || !data.categories) {
            console.error('No categories found in the data:', data);
            return;
        }

        const categories = data.categories;
        let selectedCatIds = data.selectedCategoryIds ? data.selectedCategoryIds.split(';') : [];
        const selectedCategoryIds = selectedCatIds.map(item => item.trim());
        this.disableExpandAllButton = data.selectedCategoryIds ? false : true;
        
        // Construct the category tree (parent-child structure)
        const categoryMap = new Map();
        categories.forEach(category => {
            categoryMap.set(category.Id, {
                id: category.Id,
                name: category.Name,
                parentId: category.B2C_Parent_Data_Category__c || null,
                topLevelCategory: category.B2C_Top_Level_Category__c,
                fullPath: category.KM_XML_Path__c,
                _children: []
            });
        });

        // Build category tree
        categories.forEach(category => {
            if (category.B2C_Parent_Data_Category__c) {
                const parentCategory = categoryMap.get(category.B2C_Parent_Data_Category__c);
                if (parentCategory) {
                    parentCategory._children.push(categoryMap.get(category.Id));
                }
            }
        });

        // Get top-level categories (those without a parent)
        this.data = categories.filter(category => !category.B2C_Parent_Data_Category__c)
                               .map(category => categoryMap.get(category.Id));
        
        // Store selected categories in selectedCategoryIds array for later use
        this.selectedCategoryIds = selectedCategoryIds;
        this.originalSelectedCategoryIds = [...selectedCategoryIds]; // Store the original selected category IDs
        // Create a map to store topLevelCategory and category names
        this.categoryMap = this.createCategoryMap(categories, this.selectedCategoryIds);
        this.gridExpandedRows = this.getExpandedRows(this.selectedCategoryIds);
    }

   // Function to create a map of topLevelCategory and category names
   createCategoryMap(categories, selectedCategoryIds) {
    const map = new Map();
    categories.forEach(category => {
        if (selectedCategoryIds.includes(category.Id)) {
            const topLevelCategory = category.B2C_Top_Level_Category__c;
            if (!map.has(topLevelCategory)) {
                map.set(topLevelCategory, []);
            }
            map.get(topLevelCategory).push(category.Name);
        }
    });
    return map;
}

get topLevelCategories() {
    const result = [];
    this.categoryMap.forEach((categoryNames, topLevelCategory) => {
        result.push({ 
            topLevelCategory, 
            categoryNames,
            label: `${topLevelCategory} (${categoryNames.length})`
        });
    });
    return result;
}

    handleEdit() {
        this.isModalOpen = true;  
        this.selectedCategoryIds = [...this.selectedCategoryIds];
        this.gridExpandedRows = this.getExpandedRows(this.selectedCategoryIds); 
        this.filteredData = [...this.data]; 
    }

    handleRowToggle(event){
        const rowName = event.detail.name;
        const isExpanded = event.detail.isExpanded;
        this.selectedRowsBackup = [];
        this.pillSelectedRowsBackUp = [];
        if (!isExpanded) {
            this.isCollapsing = true;
            this.selectedRowsBackup = [...this.selectedCategoryIds];
            this.pillSelectedRowsBackUp = [...this.pillSelectedRows];
            setTimeout(() => {
                this.isCollapsing = false;
            }, 0);
            
        }else {
            this.isCollapsing = false;
            this.selectedRowsBackup = [...this.selectedCategoryIds];
            this.pillSelectedRowsBackUp = [...this.pillSelectedRows];
        }
    }

    clickToExpandAll(e) {
        const grid =  this.template.querySelector('lightning-tree-grid');
        grid.expandAll();
        this.selectedRowsBackup = [...this.selectedCategoryIds];
        this.pillSelectedRowsBackUp = [...this.pillSelectedRows];
        this.isCollapsing = false;
        this.clickedCollapsedAll = false;
    }

    clickToCollapseAll(e) {
        this.isCollapsing = true;
        this.clickedCollapsedAll = true;
        const grid =  this.template.querySelector('lightning-tree-grid');
        grid.collapseAll();
        this.selectedRowsBackup = [...this.selectedCategoryIds];
        this.pillSelectedRowsBackUp = [...this.pillSelectedRows];
        setTimeout(() => {
            this.isCollapsing = false;
        }, 100);
    }


    handleRowSelection(event) {
        if (this.isCollapsing) {
            return;
        }
        const selectedRows = event.detail.selectedRows;
        // Extract selected category IDs
        const selectedIds = selectedRows.map(row => row.id);
        let uniqueCategoryIds = [...selectedIds, ...this.selectedRowsBackup]; 
        this.selectedCategoryIds = [...new Set(uniqueCategoryIds)];

        const selectedRowList = [...selectedRows, ...this.pillSelectedRowsBackUp]; 
        let uniqueRowBackup = selectedRowList.filter((value, index, self) => 
            index === self.map(obj => obj.id).indexOf(value.id)
        );

        this.pillSelectedRows = uniqueRowBackup;

        // Update the category map with the newly selected categories
        this.categoryMap = this.createCategoryMap(this.data, this.selectedCategoryIds);
        this.clickedCollapsedAll = false;
    }

    handleSearchChange(event) {
        this.isCollapsing = true;
        this.searchQuery = event.target.value.toLowerCase(); 
        this.filteredData = this.filterCategories(this.data, this.searchQuery);
        this.selectedRowsBackup = [...this.selectedCategoryIds];
        this.pillSelectedRowsBackUp = [...this.pillSelectedRows];
        //this.selectedCategoryIds = [...this.selectedCategoryIds];
        setTimeout(() => {
            this.isCollapsing = false;
        }, 0);
    }

    // Recursive function to filter categories and their children based on the search query
    filterCategories(categories, query) {
        return categories
            .filter(category => {
                const matches = category.name.toLowerCase().includes(query);
                const childMatches = this.filterCategories(category._children, query).length > 0;
                return matches || childMatches;
            })
            .map(category => {
                return {
                    ...category,
                    _children: this.filterCategories(category._children, query)
                };
            });
    }

    // Handle save button click
    handleSave() {
        if (this.selectedCategoryIds.length > 0) {
            const selectedCategoryIdsStr = this.selectedCategoryIds.join(';'); 
            updateB2CDataCategories({ articleId:this.recordId, categoryIds: selectedCategoryIdsStr })
                .then(() => {
                    this.showNotification('Success','Categories updated successfully!', 'success');
                    this.originalSelectedCategoryIds = [...this.selectedCategoryIds];
                    this.closeModal();
                })
                .catch(error => {
                    this.showNotification('error','Failed to update categories.', 'error');
                });
        } else {
            alert('Please select at least one category to save.');
        }
    }
    showNotification(titleText, messageText, variant) {
        const evt = new ShowToastEvent({
          title: titleText,
          message: messageText,
          variant: variant,
        });
        this.dispatchEvent(evt);
    }

    closeModal() {
        this.isModalOpen = false;
        this.searchQuery = '';
        this.selectedCategoryIds = [...this.originalSelectedCategoryIds]; 
        this.categoryMap = this.createCategoryMap(this.data, this.selectedCategoryIds);
        this.minimizedRows = [];
        this.selectedMinimizedRows = [];
        this.selectedRowsBackup  = [];
        this.pillSelectedRowsBackUp = [];
        setTimeout(() => {
            this.refreshData();
        }, 500);
        
    }
    refreshData() {
        this.fetchArticleData();
        this.fetchSelectedArticleData();
        this.categoryMap = this.createCategoryMap(this.data, this.selectedCategoryIds);
    }
        getExpandedRows(selectedIds) {
            const expandedRows = new Set();
            selectedIds.forEach(id => {
                let category = this.findCategoryById(id, this.data);
                while (category && category.parentId) {
                    expandedRows.add(category.parentId);
                    category = this.findCategoryById(category.parentId, this.data);
                }
            });
            // Remove top-level categories from expanded rows if they are selected
            selectedIds.forEach(id => {
                const category = this.findCategoryById(id, this.data);
                if (category && !category.parentId) {
                    expandedRows.delete(id);
                }
            });
            return Array.from(expandedRows);
        }    

        findCategoryById(id, categories) {
            for (const category of categories) {
                if (category.id === id) {
                    return category;
                }
                if (category._children) {
                    const found = this.findCategoryById(id, category._children);
                    if (found) {
                        return found;
                    }
                }
            }
            return null;
        }

        expandAllSections() {
            this.activeSections = this.topLevelCategories.map(category => category.topLevelCategory);
            this.showExpandAll = false;
        }
    
        collapseAllSections() {
            this.activeSections = [];
            this.showExpandAll = true;
        }

        handlePillRemove(event){
            const pillId = event.target.dataset.id;
            const removedPill = this.pillSelectedRows.find(pill => pill.id === pillId);
            this.pillSelectedRows = this.pillSelectedRows.filter(pill => pill.id !== pillId);
            this.selectedCategoryIds = this.selectedCategoryIds.filter(id => id !== pillId);
        }


}