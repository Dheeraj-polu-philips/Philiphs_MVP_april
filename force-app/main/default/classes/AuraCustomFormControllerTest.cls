/**
 * Created by jevgenisa on 01.10.2021.
 * 
 * Modified by Shanvi Kayal on 15.09.2024 (US3540479)


 */

@IsTest
public class AuraCustomFormControllerTest
{
    class AuraCustomFormControllerMock extends AuraCustomFormController{
        protected override List<FieldSet> getFieldSets(SObjectType objectType){
            List<FieldSet> result = new List<FieldSet>();
            FieldSet fs1 = new FieldSet();
            fs1.label='Fieldset 1';
            fs1.name='Create_form_1_some name';
            fs1.fields=new List<SObjectField>{Account.Name};
            result.add(fs1);
            FieldSet fs2 = new FieldSet();
            fs2.label='Fieldset 2';
            fs2.name='Create_form_0_some other name';
            fs2.fields=new List<SObjectField>{Account.Phone};
            result.add(fs2);
            FieldSet fs3 = new FieldSet();
            fs3.label='Fieldset';
            fs3.name='Other fieldset';
            fs3.fields=new List<SObjectField>{Account.Phone};
            result.add(fs3);
            return result;
        }
    }

    // Mock with object type prefix to test removeStart functionality
    class AuraCustomFormControllerWithPrefixMock extends AuraCustomFormController{
        protected override List<FieldSet> getFieldSets(SObjectType objectType){
            List<FieldSet> result = new List<FieldSet>();
            FieldSet fs1 = new FieldSet();
            fs1.label='Fieldset with prefix';
            fs1.name='Account.Create_form_5_test';
            fs1.fields=new List<SObjectField>{Account.Name, Account.Phone};
            result.add(fs1);
            return result;
        }
    }

    @IsTest
    static void getFieldsLayoutShouldReturnSectionsWithRightOrder(){
        List<AuraCustomFormController.SectionDto> sectionDtos = new AuraCustomFormControllerMock().getFieldsLayoutImpl('Account', true);
        System.assertEquals(2, sectionDtos.size());
        System.assertEquals(1, sectionDtos.get(0).orderNumber);
        System.assertEquals(0, sectionDtos.get(1).orderNumber);

    }
    @IsTest
    static void getFieldsLayoutShouldReturnSectionsWithRightNames(){
        List<AuraCustomFormController.SectionDto> sectionDtos = new AuraCustomFormControllerMock().getFieldsLayoutImpl('Account', true);
        System.assertEquals('Create_form_1_some name', sectionDtos.get(0).name);
        System.assertEquals('Fieldset 1', sectionDtos.get(0).label);
        System.assertEquals('Create_form_0_some other name', sectionDtos.get(1).name);
        System.assertEquals('Fieldset 2', sectionDtos.get(1).label);
    }

    @IsTest
    static void getFieldsLayoutShouldReturnSectionsWithRightFields(){
        List<AuraCustomFormController.SectionDto> sectionDtos = new AuraCustomFormControllerMock().getFieldsLayoutImpl('Account', true);
        System.assertEquals('Name', sectionDtos.get(0).fields.get(0).name);
        System.assertEquals('Phone', sectionDtos.get(1).fields.get(0).name);
    }

  @IsTest
static void getFieldsLayoutStaticMethodShouldWork() {
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];

    System.runAs(usr) {
        Test.startTest();
            List<AuraCustomFormController.SectionDto> sectionDtos = AuraCustomFormController.getFieldsLayout('Account', true);
        Test.stopTest();

        System.assertNotEquals(null, sectionDtos);
    }
}



   @IsTest
static void getFieldsByPatternWithNoMatchesShouldReturnEmpty() {
    // Get the current user to run as
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];

    System.runAs(usr) {
        Test.startTest();
            // Test when no fieldsets match the pattern
            AuraCustomFormControllerNoMatchMock mockController = new AuraCustomFormControllerNoMatchMock();
            List<AuraCustomFormController.SectionDto> sectionDtos = mockController.getFieldsLayoutImpl('Account', true);
        Test.stopTest();

        System.assertEquals(0, sectionDtos.size());
    }
}

    
@IsTest
static void getFieldsLayoutWithObjectPrefixShouldWork() {
    // Get the current user to run as
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];

    System.runAs(usr) {
        Test.startTest();
            // Test removeStart functionality with object type prefix
            AuraCustomFormControllerWithPrefixMock mockController = new AuraCustomFormControllerWithPrefixMock();
            List<AuraCustomFormController.SectionDto> sectionDtos = mockController.getFieldsLayoutImpl('Account', true);
        Test.stopTest();

        System.assertEquals(1, sectionDtos.size());
        System.assertEquals(5, sectionDtos.get(0).orderNumber);
        System.assertEquals('Account.Create_form_5_test', sectionDtos.get(0).name);
        System.assertEquals(2, sectionDtos.get(0).fields.size()); // Test multiple fields
    }
}

    // Additional mock for edit fieldsets
    class AuraCustomFormControllerEditMock extends AuraCustomFormController{
        protected override List<FieldSet> getFieldSets(SObjectType objectType){
            List<FieldSet> result = new List<FieldSet>();
            FieldSet fs1 = new FieldSet();
            fs1.label='Edit Fieldset 1';
            fs1.name='Edit_form_1_test';
            fs1.fields=new List<SObjectField>{Account.Name};
            result.add(fs1);
            return result;
        }
    }

    // Mock that returns no matching fieldsets
    class AuraCustomFormControllerNoMatchMock extends AuraCustomFormController{
        protected override List<FieldSet> getFieldSets(SObjectType objectType){
            List<FieldSet> result = new List<FieldSet>();
            FieldSet fs1 = new FieldSet();
            fs1.label='Non matching fieldset';
            fs1.name='SomeOtherFieldset';
            fs1.fields=new List<SObjectField>{Account.Name};
            result.add(fs1);
            return result;
        }
    }
   
}