<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0"
    xmlns="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math"
    exclude-result-prefixes="xs math"
    version="3.0">
    
    <!-- 2026-11-16 ebb: This identity transformation is designed to add new markup 
        as rs type="..." ref="#.."> around
    words/names in the collection files that match label values in the glossary.xml file  
    XPath processing notes
    
   <item xml:id="..."> tells the @ref value.
   <label> that is first preceding-sibling of an item is associated with that distinct identifier.
   <list that is immediate parent holds @type attribute defining the @type value. 
    -->
    
    <xsl:mode on-no-match="shallow-copy"/>
    
    <!-- ebb: Variables for reaching collection of XML files *except* for the glossary, and for the glossary itself.-->
    <xsl:variable name="markupCollection" as="document-node()+"
        select="collection('../markup/?select=*.xml')[base-uri() ! not(contains(., 'glossary')) and base-uri() ! not(contains(., 'teiHeader'))]"/>
    
    <xsl:variable name="glossary" as="document-node()"
        select="doc('../markup/glossary.xml')"/>
    
    <!-- ebb: Find the gloss item elements -->
    <xsl:variable name="glossItems" as="element()+" select="$glossary//item/list/item"/>
    
    <!--nrg: Gemini made this sort by string length so it matches longer strings first, i.e. "half-elf" before "elf", etc.-->
    <xsl:variable name="glossLabels" as="xs:string+" select="
        sort(
        distinct-values($glossary//item/list/label ! normalize-space()),
        (),
        function($label) { -string-length($label) }
        )"/>
    
    <!-- ebb: Okay, turns out we'd better concatenate these into a single ball of string. We'll string-join them with a character
    we don't expect to see in the markup documents. -->
    <xsl:variable name="glossLabelBallofString" as="xs:string" select="'(^|\s)(' || string-join($glossLabels, '|') || ')($|[\s\p{P}])'"/>
    
    <!-- ebb: gloss item xml:ids: normalize-space() to remove any additonal spaces to ease matching -->
    <xsl:variable name="glossIDs" as="xs:string+" select="$glossItems/@xml:id ! normalize-space()"/>

    <!-- ebb: While we're doing these Identity Transforms, we should pull in your teiHeader.xml file. 
        This is tricky, because it's a file with a TEI element that isn't really a TEI document. 
    So we're going to reach for it as an element node: as="node()" rather than as="document-node()".
    I made this work by setting the TEI namespace on the teiHeader element in the XML file.
    -->
    <xsl:variable name="teiHeader" as="node()" select="doc('../markup/teiHeader.xml')//*[local-name() = 'teiHeader']"/>
    
    <!--ebb: Document node processing helps us to configure our many-to-many identity transformation: -->
    <xsl:template match="/">
        <xsl:for-each select="$markupCollection">
            <!-- ebb: store the currently processing filename using base-uri(). -->
            <xsl:variable name="filename" select="base-uri() ! tokenize(., '/')[last()] ! substring-before(., '.xml')"/>
           <!-- ebb: Uncomment this to 'smoke test' the variable!  <xsl:value-of select="$filename"/> -->
            
            <!-- ebb: Store each output file in xmlOut so we don't overwrite the originals in markup/ -->
            <xsl:result-document method="xml" 
                indent="yes" href="../xmlOut/{$filename}-out.xml">
              <!-- ebb: Put in the Schema lines from your source files.-->
                <xsl:processing-instruction name="xml-model">
            <xsl:text>href="http://www.tei-c.org/release/xml/tei/custom/schema/relaxng/tei_all.rng" type="application/xml" schematypens="http://relaxng.org/ns/structure/1.0"</xsl:text>
                 </xsl:processing-instruction>
                <xsl:processing-instruction name="xml-model">
            <xsl:text>href="http://www.tei-c.org/release/xml/tei/custom/schema/relaxng/tei_all.rng" type="application/xml" schematypens="http://purl.oclc.org/dsdl/schematron"</xsl:text>
                 </xsl:processing-instruction>
                <TEI>
                        <xsl:copy-of select="$teiHeader"/>
                        <xsl:apply-templates select="descendant::text"/>
                </TEI>
            </xsl:result-document>
        </xsl:for-each>
    </xsl:template>
    
    <xsl:template match="text//*[not(ancestor-or-self::rs)]/text()[matches(., '\S+')]">
        <xsl:call-template name="wrapGlossaryTerms">
            <xsl:with-param name="input" select="string(.)"/>
            <xsl:with-param name="currentNode" select="current()"/>
        </xsl:call-template>
    </xsl:template>
    
    <xsl:template name="wrapGlossaryTerms">
        <xsl:param name="input" as="xs:string"/>
        <xsl:param name="currentNode" as="text()"/>
        <xsl:choose>
            <xsl:when test="matches($input, $glossLabelBallofString, 'i')">
                <xsl:analyze-string select="$input" regex="^(.*?)({$glossLabelBallofString})(.*)$" flags="is">
                    <xsl:matching-substring>
                        <!-- 1. Text before the match -->
                        <xsl:value-of select="regex-group(1)"/>
                        <!-- 2. Leading space or start-of-string (inside group 2) -->
                        <xsl:value-of select="regex-group(3)"/>
                        
                        <xsl:variable name="matchedTerm" select="regex-group(4)"/>
                        <xsl:variable name="matchingGloss" as="element()?"
                            select="$glossary//label[lower-case(normalize-space()) = lower-case($matchedTerm)]"/>
                        
                        <xsl:choose>
                            <xsl:when test="exists($matchingGloss) and ($currentNode/ancestor::label or not(contains(lower-case($currentNode/ancestor::div[1]/@n), lower-case($matchedTerm))))">
                                <rs type="#{$matchingGloss/parent::list/@xml:id}"
                                    ref="#{$matchingGloss/following-sibling::item[1]/@xml:id}">
                                    <xsl:value-of select="$matchedTerm"/>
                                </rs>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="$matchedTerm"/>
                            </xsl:otherwise>
                        </xsl:choose>
                        
                        <!-- 3. Pass trailing space/punctuation (group 5) + remainder (group 6) into next pass -->
                        <xsl:call-template name="wrapGlossaryTerms">
                            <xsl:with-param name="input" select="regex-group(5) || regex-group(6)"/>
                            <xsl:with-param name="currentNode" select="$currentNode"/>
                        </xsl:call-template>
                    </xsl:matching-substring>
                    <xsl:non-matching-substring>
                        <xsl:value-of select="."/>
                    </xsl:non-matching-substring>
                </xsl:analyze-string>
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="$input"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

</xsl:stylesheet>