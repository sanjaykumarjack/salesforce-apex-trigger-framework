public with sharing class AccountTriggerHandler {

    private static Set<Id> processedIds = new Set<Id>();

    public static void onBeforeInsert(List<Account> newList) {
        AccountService.setDefaultValues(newList);
    }

    public static void onBeforeUpdate(List<Account> newList, Map<Id, Account> oldMap) {
        List<Account> changedAccounts = new List<Account>();
        for (Account acc : newList) {
            if (acc.AnnualRevenue != oldMap.get(acc.Id).AnnualRevenue
                && !processedIds.contains(acc.Id)) {
                changedAccounts.add(acc);
                processedIds.add(acc.Id);
            }
        }
        if (!changedAccounts.isEmpty()) {
            AccountService.updateSegment(changedAccounts);
        }
    }

    public static void onBeforeDelete(List<Account> oldList) {
        AccountService.validateDeletion(oldList);
    }

    public static void onAfterInsert(List<Account> newList) {
        AccountService.createRelatedRecords(newList);
    }

    public static void onAfterUpdate(List<Account> newList, Map<Id, Account> oldMap) {
        AccountService.handlePostUpdate(newList, oldMap);
    }
}
