public with sharing class AccountService {

    public static void setDefaultValues(List<Account> newList) {
        for (Account acc : newList) {
            if (String.isBlank(acc.Rating)) {
                acc.Rating = 'Cold';
            }
            if (String.isBlank(acc.Type)) {
                acc.Type = 'Prospect';
            }
        }
    }

    public static void updateSegment(List<Account> accounts) {
        for (Account acc : accounts) {
            if (acc.AnnualRevenue == null) {
                acc.Description = 'Segment: Unclassified';
            } else if (acc.AnnualRevenue >= 10000000) {
                acc.Description = 'Segment: Enterprise';
            } else if (acc.AnnualRevenue >= 1000000) {
                acc.Description = 'Segment: Mid-Market';
            } else {
                acc.Description = 'Segment: SMB';
            }
        }
    }

    public static void validateDeletion(List<Account> oldList) {
        Set<Id> accountIds = new Set<Id>();
        for (Account acc : oldList) {
            accountIds.add(acc.Id);
        }
        Map<Id, Account> accountsWithOpps = new Map<Id, Account>([
            SELECT Id, Name,
                (SELECT Id FROM Opportunities WHERE IsClosed = false)
            FROM Account
            WHERE Id IN :accountIds
        ]);
        for (Account acc : oldList) {
            Account queried = accountsWithOpps.get(acc.Id);
            if (queried != null && !queried.Opportunities.isEmpty()) {
                acc.addError(
                    'Cannot delete Account with open Opportunities.'
                );
            }
        }
    }

    public static void createRelatedRecords(List<Account> newList) {
        List<Task> tasksToCreate = new List<Task>();
        for (Account acc : newList) {
            tasksToCreate.add(new Task(
                Subject = 'Initial Contact: ' + acc.Name,
                WhatId = acc.Id,
                Status = 'Not Started',
                Priority = 'Normal',
                ActivityDate = System.today().addDays(3)
            ));
        }
        if (!tasksToCreate.isEmpty()) {
            Database.insert(tasksToCreate, false);
        }
    }

    public static void handlePostUpdate(List<Account> newList, Map<Id, Account> oldMap) {
        Set<Id> changedIds = new Set<Id>();
        for (Account acc : newList) {
            if (acc.Industry != oldMap.get(acc.Id).Industry) {
                changedIds.add(acc.Id);
            }
        }
        if (changedIds.isEmpty()) return;
        List<Contact> contactsToUpdate = new List<Contact>();
        for (Contact con : [
            SELECT Id, AccountId, Department
            FROM Contact
            WHERE AccountId IN :changedIds
        ]) {
            for (Account acc : newList) {
                if (acc.Id == con.AccountId) {
                    con.Department = acc.Industry;
                    contactsToUpdate.add(con);
                }
            }
        }
        if (!contactsToUpdate.isEmpty()) {
            Database.update(contactsToUpdate, false);
        }
    }
}
