import { LightningElement, track,wire,api } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import ChartJS from '@salesforce/resourceUrl/chartjs';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import getMonthlyRecommendationData from '@salesforce/apex/ContactRecommendationChartData.getWeeklyRecommendationData';
export default class LineChart extends NavigationMixin(LightningElement) {
    chart;
    @track error;
    @track isChartJsInitialized;
    @api recordId;
    
    records;

    getCurrentWeek() { 
        const now = new Date(); const start = new Date(now.getFullYear(), 0, 1);
         const diff = (now - start + (start.getTimezoneOffset() - now.getTimezoneOffset()) * 60000); 
         const oneWeek = 604800000; 
         // Number of milliseconds in one week 
         const weekNumber = Math.floor(diff / oneWeek); return weekNumber; }

    buildDynamicMap(data) {
        const maxWeek = this.getCurrentWeek();
        const filledData = {};
        const year = new Date().getFullYear();
        Object.values(data).forEach(weekData => {
          filledData[year + '-' +weekData.week] = weekData;
        });
        for (let week = 1; week <= maxWeek; week++) {
          if (!filledData[year + '-' +week]) {
            let previousWeek = week - 1;
            while (!filledData[ year + '-' +(week - 1)] && previousWeek > 0) {
              previousWeek--;
            }
            if (previousWeek > 0) {
                filledData[year + '-' +week] = {
                oralBValue: filledData[year + '-' +previousWeek].oralBValue,
                othersValue: filledData[year + '-' +previousWeek].othersValue,
                sonicareValue: filledData[year + '-' +previousWeek].sonicareValue,
                week: week,
                year: year 
              };
            }
          }
        }
        return filledData;
      }

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
        }
    }

    @wire(getMonthlyRecommendationData, { 'contactId': '$recordId' })
    wiredRecommendationData({ error, data }) {
        console.log('data',data)
        if(data) {
            this.records = this.buildDynamicMap(JSON.parse(JSON.stringify(data)));
        }
        
    }

    renderedCallback() {
        if (this.isChartJsInitialized) {
            return;
        }
        this.isChartJsInitialized = true;

        loadScript(this, ChartJS)
            .then(() => {
                window.setTimeout(()=> {
                    this.initializeChart();
                },2000)
                                    
            })
            .catch(error => {
                this.error = error;
            });
    }
    generateDataset(label, color){
            // Create an array of 52 values where the first 25 are 0
            const data = Array.from({ length: 52 }, (_, i) => i < 25 ? 0 : Math.floor(Math.random() * 12) + 1);
            return {
                label: label,
                data: data,
                borderColor: color,
                fill: false
            };
        }
    
    
 initializeWeeklyData(year) {
    const weeksInYear = 52;
    const initializedData = {};

    for (let week = 1; week <= weeksInYear; week++) {
        const key = `${year}-${week}`;
        initializedData[key] = {
            week: week,
            year: year,
            oralBValue: 0,
            othersValue: 0,
            sonicareValue: 0
        };
    }

    return initializedData;
}

 populateWeeklyData(year, existingData) {
    const initializedData = this.initializeWeeklyData(year);
    
    for (const key in existingData) {
        if (initializedData.hasOwnProperty(key)) {
            const existingEntry = existingData[key];
            initializedData[key].oralBValue = existingEntry.oralBValue.length ? existingEntry.oralBValue[0] : 0;
            initializedData[key].othersValue = existingEntry.othersValue.length ? existingEntry.othersValue[0] : 0;
            initializedData[key].sonicareValue = existingEntry.sonicareValue.length ? existingEntry.sonicareValue[0] : 0;
        }
    }

    return initializedData;
}

 formValuesArray(completeData, valueType) {
    const year = new Date().getFullYear();
    const weeksInYear = 52;
    const valuesArray = new Array(weeksInYear).fill(0);

    for (let week = 1; week <= weeksInYear; week++) {
        const key = `${year}-${week}`;
        if (completeData[key] && completeData[key][valueType] !== undefined) {
            valuesArray[week] = completeData[key][valueType];
        }
    }

    return valuesArray;
}


    initializeChart() {
        const ctx = this.template.querySelector('canvas.chart').getContext('2d');
        const labels = Array.from({ length: 52 }, (_, i) => `${i}`);


        
const year = new Date().getFullYear();
const completeData = this.populateWeeklyData(year, this.records);
const oralBValues = this.formValuesArray(completeData, 'oralBValue');
const othersValues = this.formValuesArray(completeData, 'othersValue');
const sonicareValues = this.formValuesArray(completeData, 'sonicareValue');
oralBValues.shift();
othersValues.shift();
sonicareValues.shift();


        const dataset1 ={
            label: 'oralB',
            data: oralBValues,
            borderColor: 'blue',
            fill: false
        };
        const dataset2 =  { 
            label: 'other',
            data: othersValues,
            borderColor: 'green',
            fill: false
        };
        const dataset3 =  {
            label: 'Sonicare',
            data: sonicareValues,
            borderColor: 'red',
            fill: false
        };
        this.chart = new Chart(ctx, {
            type: 'line',
            data: {
                labels: labels,
                datasets: [dataset1, dataset2, dataset3]
            },
            options: {
                responsive: true,
                tooltips: {
                    mode: 'index',
                    intersect: false
                },
                hover: {
                    mode: 'nearest',
                    intersect: true
                },
                scales: {
                    xAxes: [{
                        display: true,
                        scaleLabel: {
                            display: true,
                            labelString: 'Week Number'
                        }
                    }],
                    yAxes: [{
                        display: true,
                        scaleLabel: {
                            display: true,
                            labelString: 'Recomendations Per Week'
                        }
                    }]
                }
            }
        });
    }
}