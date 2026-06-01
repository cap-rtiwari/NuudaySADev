import { LightningElement } from 'lwc';
import Next from '@salesforce/label/c.Next';
import Previous from '@salesforce/label/c.Previous';

export default class Paginator extends LightningElement {

    label = {Previous, Next};

    previousHandler() {
        this.dispatchEvent(new CustomEvent('previous'));
    }

    nextHandler() {
        this.dispatchEvent(new CustomEvent('next'));
    }
}