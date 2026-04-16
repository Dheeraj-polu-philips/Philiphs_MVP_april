import { LightningElement, api } from 'lwc';
export default class WCClaimRepairData extends LightningElement {
    @api section;
    @api defect;
    @api repair;
    @api sectionComment;
    @api defectComment;
    @api repairComment;
}