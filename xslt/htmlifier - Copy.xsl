<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0"
    xmlns="http://www.w3.org/1999/xhtml"
    version="3.0">
    
    <xsl:output method="xhtml" html-version="5" omit-xml-declaration="yes" 
        include-content-type="no" indent="yes"/>
    
    <xsl:template name="header">
        <div class="text-frame">
            <header>
                <h1 class="header">Guide to the Advanced Dungeons &amp; Dragons First Edition Player's
                    Handbook</h1>
                <h2 class="header">Created by <span title="doofus">Dash Geiser</span>, Rayne Robertson, and Nick Grundman for DIGIT
                    110 at PSU Behrend</h2>
                <nav>
                    <a href="index.html">home</a> | 
                    <a href="toc.html">table of contents</a> | 
                    <a href="classes.html">classes</a> |
                    <a href="races.html">races</a>
                </nav>
            </header>
        </div>
    </xsl:template>

</xsl:stylesheet>
