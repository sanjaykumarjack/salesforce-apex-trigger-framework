@isTest
private class AccountTriggerHandlerTest {

    @isTest
    static void testBeforeInsert_DefaultValuesSet() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 200; i++) {
            accounts.add(new Account(Name = 'Insert Test ' + i));
        }
        Test.startTest();
        insert accounts;
        Test.stopTest();
        List<Account> inserted = [
            SELECT Id, Rating, Type FROM Account
            WHERE Name LIKE 'Insert Test%'
        ];
        System.assertEquals(200, inserted.size());
        for (Account acc : inserted) {
            System.assertEquals('Cold', acc.Rating);
            System.assertEquals('Prospect', acc.Type);
        }
    }

    @isTest
    static void testBeforeUpdate_SegmentUpdated() {
        Account acc = new Account(
            Name = 'Segment Test Account',
            AnnualRevenue = 100
        );
        insert acc;

        Test.startTest();
        acc.AnnualRevenue = 15000000;
        update acc;
        Test.stopTest();

        Account updated = [
            SELECT Id, Description FROM Account WHERE Id = :acc.Id
        ];
        System.assert(
            updated.Description.contains('Enterprise'),
            'Expected Enterprise but got: ' + updated.Description
        );
    }

    @isTest
    static void testAfterInsert_TasksCreated() {
        List<Account> newAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            newAccounts.add(new Account(Name = 'Task Test ' + i));
        }
        Test.startTest();
        insert newAccounts;
        Test.stopTest();
        Set<Id> ids = new Map<Id, Account>(newAccounts).keySet();
        List<Task> tasks = [SELECT Id FROM Task WHERE WhatId IN :ids];
        System.assertEquals(5, tasks.size());
    }

    @isTest
    static void testBeforeDelete_BlockedWithOpenOpp() {
        Account acc = new Account(Name = 'Delete Test');
        insert acc;
        Opportunity opp = new Opportunity(
            Name = 'Open Opp',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = System.today().addDays(30)
        );
        insert opp;
        Test.startTest();
        try {
            delete acc;
            System.assert(false, 'Should have thrown');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('open Opportunities'));
        }
        Test.stopTest();
    }

    @isTest
    static void testBeforeDelete_AllowedWithNoOpenOpp() {
        Account acc = new Account(Name = 'Safe Delete');
        insert acc;
        Test.startTest();
        try {
            delete acc;
            System.assert(true);
        } catch (DmlException e) {
            System.assert(false, e.getMessage());
        }
        Test.stopTest();
    }
}
