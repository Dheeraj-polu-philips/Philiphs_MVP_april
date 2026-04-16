/**
 * Created by jevgenisa on 22.07.2021.
 */

public virtual class AuraCustomFormController {

    private final static Pattern createFieldsetPattern =Pattern.compile('Create_form_(\\d+)_(.+)');
    private final static Pattern editFieldsetPattern =Pattern.compile('Edit_form_(\\d+)_(.+)');


    @AuraEnabled(Cacheable=true)
    public static List<SectionDto> getFieldsLayout(String objType, Boolean isCreate){
        return new AuraCustomFormController().getFieldsLayoutImpl(objType, isCreate);
    }

    public List<SectionDto> getFieldsLayoutImpl(String objType, Boolean isCreate){
        return getFieldsByPattern(objType, createFieldsetPattern);
        //Currently loading only Create_form fieldSets
        //return getFieldsByPattern(objType, isCreate ? createFieldsetPattern : editFieldsetPattern);
    }

    private List<SectionDto> getFieldsByPattern(String objType, Pattern pattern){
        List<SectionDto> result = new List<SectionDto>();
        List<FieldSet> allFieldSets = getFieldSets(((SObject) Type.forName(objType).newInstance()).getSObjectType());
        for(FieldSet fieldset : allFieldSets){
            String fieldSetDevNameWithoutObjType = fieldset.name.removeStart(objType+'.');
            Matcher m = pattern.matcher(fieldSetDevNameWithoutObjType);
            if(!m.matches())
                continue;
            Integer orderNumber = Integer.valueOf(m.group(1));
            SectionDto s = new SectionDto();
            s.orderNumber=orderNumber;
            s.label=fieldset.label;
            s.name=fieldset.name;
            s.fields=new List<AuraCustomFormController.FieldDto>();
            for (SObjectField f : fieldset.fields){
                s.fields.add(new FieldDto(f.getDescribe().getName()));
            }
            result.add(s);
        }
        return result;
    }

    protected virtual List<FieldSet> getFieldSets(SObjectType objectType){
        Map<String, Schema.FieldSet> allFieldSets = objectType.getDescribe().fieldSets.getMap();
        List<FieldSet> result = new List<FieldSet>();
        for(String k : allFieldSets.keySet()){
            FieldSet fs = new FieldSet();
            fs.label=allFieldSets.get(k).label;
            fs.name=allFieldSets.get(k).name;
            fs.fields=new List<SObjectField>();
            for(FieldSetMember fsm : allFieldSets.get(k).fields){
                fs.fields.add(fsm.SObjectField);
            }
            result.add(fs);
        }
        return result;
    }

    @TestVisible
    private class FieldSet{
        public String label;
        public String name;
        public List<SObjectField> fields;
    }


    @TestVisible
    class SectionDto{
        @AuraEnabled
        public Integer orderNumber;
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String name;
        @AuraEnabled
        public List<FieldDto> fields;
    }

    @TestVisible
    class FieldDto{
        FieldDto(String name){
            this.name=name;
        }
        @AuraEnabled
        public String name;
    }

}