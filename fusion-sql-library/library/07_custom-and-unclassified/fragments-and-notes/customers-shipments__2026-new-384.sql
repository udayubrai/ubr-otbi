-- ============================================================
-- REPORT  : Customers Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 384.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : customers, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<saw:report xmlns:saw="com.siebel.analytics.web/report/v1.1" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:sawx="com.siebel.analytics.web/expression/v1.1" xmlVersion="201201160" appObjectID="9f628552-24a8-4d36-9565-2e2139cc4342~11.13.22.01.0.0">  
   <saw:criteria xsi:type="saw:simpleCriteria" subjectArea="&quot;Receivables - Customer Real Time&quot;" withinHierarchy="true">    
      <saw:columns>            
         <saw:column xsi:type="saw:regularColumn" columnID="c70b4fb974525d83f">        
            <saw:columnFormula>          
               <sawx:expr xsi:type="sawx:sqlExpression">"Customer Information"."Customer Name"</sawx:expr>        </saw:columnFormula>      </saw:column>      
         <saw:column xsi:type="saw:regularColumn" columnID="cb6f9771a830dc38d">
            <saw:columnFormula>
               <sawx:expr xsi:type="sawx:sqlExpression">"Customer Information"."Country"</sawx:expr></saw:columnFormula></saw:column>
         <saw:column xsi:type="saw:regularColumn" columnID="cf98e4921eca36010">        
            <saw:columnFormula>          
               <sawx:expr xsi:type="sawx:sqlExpression">"Customer Account Details"."Customer Account Number"</sawx:expr>        </saw:columnFormula>        
            <saw:displayFormat>          
               <saw:formatSpec suppress="suppress" paddingTop="2" paddingBottom="2" wrapText="true"/>        </saw:displayFormat>        
            <saw:columnHeading>          
               <saw:displayFormat>            
                  <saw:formatSpec/>          </saw:displayFormat>        </saw:columnHeading>      </saw:column>      
         <saw:column xsi:type="saw:regularColumn" columnID="ce3e30129287e1b5e">
            <saw:columnFormula>
               <sawx:expr xsi:type="sawx:sqlExpression">"Customer Account Details"."Customer Account Class Code"</sawx:expr></saw:columnFormula></saw:column>
         <saw:column xsi:type="saw:regularColumn" columnID="ca4c2f6e305f51779">        
            <saw:columnFormula>          
               <sawx:expr xsi:type="sawx:sqlExpression">"Contact Details"."Account Contact Number"</sawx:expr>        </saw:columnFormula>        
            <saw:displayFormat>          
               <saw:formatSpec suppress="suppress" hAlign="left" vAlign="top" paddingTop="2" paddingBottom="2" wrapText="true"/>        </saw:displayFormat>        
            <saw:tableHeading>          
               <saw:caption fmt="html" captionID="kcap1423702900810_62">            
                  <saw:text>Contact Details</saw:text>          </saw:caption>        </saw:tableHeading>        
            <saw:columnHeading>          
               <saw:caption fmt="html" captionID="kcap1423702900810_63">            
                  <saw:text>Person Number</saw:text>          </saw:caption>          
               <saw:displayFormat>            
                  <saw:formatSpec/>          </saw:displayFormat>        </saw:columnHeading>      </saw:column>      
         <saw:column xsi:type="saw:regularColumn" columnID="cb26cfb43375c1cb8">        
            <saw:columnFormula>          
               <sawx:expr xsi:type="sawx:sqlExpression">case when "Contact Details"."Account Contact Last Name" is not null then "Contact Details"."Account Contact Last Name" end || case when "Contact Details"."Account Contact First Name" is not null then ', ' ||"Contact Details"."Account Contact First Name" end</sawx:expr>        </saw:columnFormula>        
            <saw:displayFormat>          
               <saw:formatSpec suppress="suppress" hAlign="left" vAlign="top" paddingTop="2" paddingBottom="2" wrapText="true"/>        </saw:displayFormat>        
            <saw:tableHeading>          
               <saw:caption fmt="html" captionID="kcap1424739688876_30">            
                  <saw:text>Contact Details</saw:text>          </saw:caption>        </saw:tableHeading>        
            <saw:columnHeading>          
               <saw:displayFormat>            
                  <saw:formatSpec/>          </saw:displayFormat>          
               <saw:caption fmt="html" oldID="kcap1424739688876_31" captionID="kcap1424912492613_3">            
                  <saw:text>Person Name</saw:text>          </saw:caption>        </saw:columnHeading>      </saw:column>      
         <saw:column xsi:type="saw:regularColumn" columnID="cfcd556e39c96ba96">        
            <saw:columnFormula>          
               <sawx:expr xsi:type="sawx:sqlExpression">"Contact User Responsibilities"."Account Contact Job Title"</sawx:expr>        </saw:columnFormula>        
            <saw:displayFormat>          
               <saw:formatSpec suppress="suppress" hAlign="left" vAlign="top" paddingTop="2" paddingBottom="2" wrapText="true"/>        </saw:displayFormat>        
            <saw:tableHeading>          
               <saw:caption fmt="html" captionID="kcap1424739688876_32">            
                  <saw:text>Contact User Responsibilities</saw:text>          </saw:caption>        </saw:tableHeading>        
            <saw:columnHeading>          
               <saw:displayFormat>            
                  <saw:formatSpec/>          </saw:displayFormat>          
               <saw:caption fmt="html" captionID="kcap1424739688876_33">            
                  <saw:text>Job Title</saw:text>          </saw:caption>        </saw:columnHeading>      </saw:column>      
         <saw:column xsi:type="saw:regularColumn" columnID="c6f124fd911dc09dc">        
            <saw:columnFormula>          
               <sawx:expr xsi:type="sawx:sqlExpression">"Contact User Responsibilities"."Account Responsibility Type"</sawx:expr>        </saw:columnFormula>        
            <saw:displayFormat>          
               <saw:formatSpec suppress="suppress" hAlign="left" vAlign="top" paddingTop="2" paddingBottom="2" wrapText="true"/>        </saw:displayFormat>        
            <saw:tableHeading>          
               <saw:caption fmt="html" captionID="kcap1423702900810_66">            
                  <saw:text>Contact User Responsibilities</saw:text>          </saw:caption>        </saw:tableHeading>        
            <saw:columnHeading>          
               <saw:caption fmt="html" captionID="kcap1423702900810_67">            
                  <saw:text>Responsibility Type</saw:text>          </saw:caption>          
               <saw:displayFormat>            
                  <saw:formatSpec/>          </saw:displayFormat>        </saw:columnHeading>      </saw:column>      
         <saw:column xsi:type="saw:regularColumn" columnID="c6fb73e2826c2c310">        
            <saw:columnFormula>          
               <sawx:expr xsi:type="sawx:sqlExpression">"Contact User Details"."Account Contact Point Type"</sawx:expr>        </saw:columnFormula>        
            <saw:displayFormat>          
               <saw:formatSpec suppress="suppress" hAlign="left" vAlign="top" paddingTop="2" paddingBottom="2" wrapText="true"/>        </saw:displayFormat>        
            <saw:tableHeading>          
               <saw:caption fmt="html" captionID="kcap1423702900810_70">            
                  <saw:text>Contact User Details</saw:text>          </saw:caption>        </saw:tableHeading>        
            <saw:columnHeading>          
               <saw:caption fmt="html" oldID="kcap1424739688876_34" captionID="kcap1424826088954_40">            
                  <saw:text>Contact Point Type</saw:text>          </saw:caption>          
               <saw:displayFormat>            
                  <saw:formatSpec/>          </saw:displayFormat>        </saw:columnHeading>      </saw:column>      
         <saw:column xsi:type="saw:regularColumn" columnID="c3bebb136a4c962f4">        
            <saw:columnFormula>          
               <sawx:expr xsi:type="sawx:sqlExpression">"Contact User Details"."Account Contact Point Value"</sawx:expr>        </saw:columnFormula>        
            <saw:displayFormat>          
               <saw:formatSpec suppress="suppress" hAlign="left" vAlign="top" paddingTop="2" paddingBottom="2" wrapText="true"/>        </saw:displayFormat>        
            <saw:tableHeading>          
               <saw:caption fmt="html" captionID="kcap1423702900810_72">            
                  <saw:text>Contact User Details</saw:text>          </saw:caption>        </saw:tableHeading>        
            <saw:columnHeading>          
               <saw:caption fmt="html" oldID="kcap1424826088954_41" captionID="kcap1424912492613_4">            
                  <saw:text>Contact Point Value</saw:text>          </saw:caption>          
               <saw:displayFormat>            
                  <saw:formatSpec/>          </saw:displayFormat>        </saw:columnHeading>      </saw:column>                                              
         <saw:column xsi:type="saw:regularColumn" columnID="c2bbbc13bbf2d062a">
            <saw:columnFormula>
               <sawx:expr xsi:type="sawx:sqlExpression">"Site Address Purpose"."Site Use Location"</sawx:expr></saw:columnFormula></saw:column></saw:columns>      
      <saw:filter>
         <sawx:expr xsi:type="sawx:savedFilter" path="/shared/Custom/Automus Reports/Customer Dashboard/Report Components/Customer Common Filters" name="Customer Common Filters"/></saw:filter></saw:criteria>  
   <saw:interactionOptions drill="true" movecolumns="true" sortcolumns="true" addremovevalues="false" groupoperations="false" calcitemoperations="false" showhidesubtotal="false" showhiderunningsum="false" inclexclcolumns="true" hidecolumns="false"/>  
   <saw:views textDelivery="compoundView!2" parentsBefore="true" includeNewColumns="true" nullSuppress="true" valueHierarchyIndent="false" currentView="4">    
      <saw:view xsi:type="saw:tableView" name="tableView!1" scrollingEnabled="false" autoPreview="false" deck="top" repeat="false">      
         <saw:viewCaption>        
            <saw:caption oldID="kcap1424739688876_26" captionID="kcap1424826088954_37">          
               <saw:text>Site</saw:text>        </saw:caption>      </saw:viewCaption>          
         <saw:edges>
            <saw:edge axis="page" showColumnHeader="true"/>
            <saw:edge axis="section" insertPageBreak="false" showBlankRows="false" showColumnHeader="true">          
               <saw:displayFormat>            
                  <saw:formatSpec wrapText="true"/>          </saw:displayFormat>                  </saw:edge>
            <saw:edge axis="row" showColumnHeader="true">                  
               <saw:edgeLayers>
                  <saw:edgeLayer type="column" columnID="c70b4fb974525d83f" insertPageBreak="false"/>
                  <saw:edgeLayer type="column" columnID="cf98e4921eca36010"/>
                  <saw:edgeLayer type="column" columnID="ce3e30129287e1b5e"/>
                  <saw:edgeLayer type="column" columnID="cb6f9771a830dc38d"/>
                  <saw:edgeLayer type="column" columnID="c2bbbc13bbf2d062a"/></saw:edgeLayers></saw:edge>
            <saw:edge axis="column" showColumnHeader="rollover"/></saw:edges></saw:view>        
      <saw:view xsi:type="saw:viewSelector" name="viewSelector!1">      
         <saw:viewSelectorCaption position="left">        
            <saw:caption captionID="kcap1424826088954_38">          
               <saw:text>View by</saw:text>        </saw:caption>      </saw:viewSelectorCaption>      
         <saw:viewList>                      
            <saw:viewItem type="view" name="tableView!2"/>
            <saw:viewItem type="view" name="tableView!1"/></saw:viewList>    </saw:view>    
      <saw:view xsi:type="saw:tableView" name="tableView!2" scrollingEnabled="false" autoPreview="false" deck="top" rowsPerPage="30" repeat="false">      
         <saw:viewCaption>        
            <saw:caption oldID="kcap1424739688876_27" captionID="kcap1424826088954_39">          
               <saw:text>Account</saw:text>        </saw:caption>      </saw:viewCaption>          
         <saw:edges>
            <saw:edge axis="page" showColumnHeader="true"/>
            <saw:edge axis="section" insertPageBreak="false" showBlankRows="false" showColumnHeader="true">          
               <saw:displayFormat>            
                  <saw:formatSpec wrapText="true"/>          </saw:displayFormat>                  </saw:edge>
            <saw:edge axis="row" showColumnHeader="true">                  
               <saw:edgeLayers>
                  <saw:edgeLayer type="column" columnID="c70b4fb974525d83f" insertPageBreak="false"/>
                  <saw:edgeLayer type="column" columnID="cf98e4921eca36010"/>
                  <saw:edgeLayer type="column" columnID="ca4c2f6e305f51779"/>
                  <saw:edgeLayer type="column" columnID="cb26cfb43375c1cb8"/>
                  <saw:edgeLayer type="column" columnID="cfcd556e39c96ba96"/>
                  <saw:edgeLayer type="column" columnID="c6f124fd911dc09dc"/>
                  <saw:edgeLayer type="column" columnID="c6fb73e2826c2c310"/>
                  <saw:edgeLayer type="column" columnID="c3bebb136a4c962f4"/></saw:edgeLayers></saw:edge>
            <saw:edge axis="column" showColumnHeader="rollover"/></saw:edges></saw:view>    
      <saw:view xsi:type="saw:compoundView" name="compoundView!2">          
         <saw:cvTable>
            <saw:cvRow>
               <saw:cvCell viewName="viewSelector!1"/></saw:cvRow></saw:cvTable></saw:view>    
      <saw:view xsi:type="saw:titleView" name="titleView!1" includeName="true" startedDisplay="none"/>  
      <saw:view xsi:type="saw:htmlview" name="htmlview!1"/></saw:views>
   <saw:prompts scope="report" subjectArea="&quot;Receivables - Customer Real Time&quot;"/></saw:report>