/**
 * @description       : Schedule the batch class ServiceContactDeactivationBatch
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified on  : 07-17-2020
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver   Date           Author            Modification
 * 1.0   17-Juli-2020   Lars Østergaard   Initial Version, SFT-1172
**/
public without sharing class ServiceContactDeactivationScheduler implements Schedulable{
    public void execute(SchedulableContext ctx){
        Database.executeBatch(new ServiceContactDeactivationBatch());
    }
}