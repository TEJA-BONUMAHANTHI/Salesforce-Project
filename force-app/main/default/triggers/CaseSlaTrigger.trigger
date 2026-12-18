trigger CaseSlaTrigger on Case (before insert, before update) {
    CaseSlaTriggerHandler.beforeSave(Trigger.new, Trigger.isUpdate ? Trigger.oldMap : null);
}
