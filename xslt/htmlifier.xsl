<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0"
    xmlns="http://www.w3.org/1999/xhtml"
    version="3.0">
    
    <xsl:output method="xhtml" html-version="5" omit-xml-declaration="yes" 
        include-content-type="no" indent="yes"/>
    
    <!--nrg: adds the header and navbar onto the HTML file-->
    <xsl:template match="/">
        <xsl:result-document href="../docs/classes.html">
            <html>
                <head>
                    <title>AD&amp;D 1e Player's Handbook</title>
                    <meta charset="UTF-8" />
                    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
                    <link rel="stylesheet" type="text/css" href="style.css" />
                    <script type="text/javascript" src="script.js" defer="defer"/>
                </head>               
                <body class="no-transition">
                    <div class="text-frame">
                        <header>
                            <h1 class="header">Guide to the Advanced Dungeons &amp; Dragons First Edition Player's
                                Handbook</h1>
                            <h2 class="header">Created by <span title="doofus">Dash Geiser</span>, Rayne Robertson, and Nick Grundman for DIGIT
                                110 at PSU Behrend</h2>
                            <nav>
                                <a href="index.html">HOME</a> | 
                                <a href="toc.html">table of contents</a> | 
                                <a href="classes.html">classes</a> |
                                <a href="races.html">races</a> |
                                <a href="spells.html">spells</a>
                            </nav>
                        </header>
                    </div>
                    <xsl:apply-templates select="//body"/>
                </body>
            </html>
        </xsl:result-document>
        <xsl:result-document href="../docs/toc.html">
            <html>
                <head>
                    <title>AD&amp;D 1e Player's Handbook</title>
                    <meta charset="UTF-8" />
                    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
                    <link rel="stylesheet" type="text/css" href="style.css" />
                    <script type="text/javascript" src="script.js" defer="defer"/>
                </head>               
                <body class="no-transition">
                    <div class="text-frame">
                        <header>
                            <h1 class="header">Guide to the Advanced Dungeons &amp; Dragons First Edition Player's
                                Handbook</h1>
                            <h2 class="header">Created by <span title="doofus">Dash Geiser</span>, Rayne Robertson, and Nick Grundman for DIGIT
                                110 at PSU Behrend</h2>
                            <nav>
                                <a href="index.html">HOME</a> | 
                                <a href="toc.html">table of contents</a> | 
                                <a href="classes.html">classes</a> |
                                <a href="races.html">races</a> |
                                <a href="spells.html">spells</a>
                            </nav>
                        </header>
                    </div>
                    <figure>
                        <div class="text-frame" id="toc">
                            <div class="content">
                                <table class="styled-table">
                                    <tr>
                                        <th>Class</th>
                                        <th>Tooltip Information</th>
                                    </tr>
                                    <xsl:apply-templates mode="toc" select="//body"/>
                                </table>
                            </div>
                        </div>
                    </figure>
                </body>
            </html>
        </xsl:result-document>
    </xsl:template> 
    
    <!--nrg: accessing the glossary-->
    <xsl:variable name="glossary" as="document-node()"
        select="doc('../markup/glossary.xml')"/>
    
    <!--nrg: creates the table of contents links and populates with tooltip data-->
    <xsl:template match="div" mode="toc">
        <xsl:variable name="currentDiv" as="element(div)" select="current()"/>
        
        <tr>
            <td>
                <a href="classes.html#{@n}">
                    <!--nrg: returns the id of each class with the first letter uppercased-->
                    <xsl:value-of select="concat(upper-case(substring(@n, 1, 1)), substring(@n, 2))"/>
                </a>
            </td>
            <td>
                <div class="content">
                    <table class="styled-table" id="{lower-case(current()/@n)}">
                        <tr>
                            <th>Tooltip</th>
                            <th>Count</th>
                        </tr>
                        <xsl:for-each select="distinct-values(descendant::rs/text() ! normalize-space() ! lower-case(.))">
                            <xsl:sort select="$currentDiv//rs[lower-case(normalize-space(text())) eq current()] => count()" data-type="number" order="descending"/>
                            <tr>
                                <td>
                                    <xsl:value-of select="lower-case(current())"/>
                                </td>
                                <td>
                                    <xsl:value-of select="$currentDiv//rs[lower-case(normalize-space(text())) eq current()] => count()"/>
                                </td>
                            </tr>
                        </xsl:for-each>
                    </table>
                </div>
            </td>
        </tr>
    </xsl:template>
    
    <!--nrg: separates page into a new <figure> for every <div>-->
    <xsl:template match="div">
            <figure>
                <div class="text-frame" id="{@n}">
                    <div class="content-cols">
                        <xsl:apply-templates/>
                    </div>
                </div>
            </figure>
    </xsl:template>
    
    <!--nrg: adds in the body of the text -->
    <xsl:template match="p">
        <p>
            <xsl:apply-templates/>
        </p>
    </xsl:template>
    
    <!--nrg: formats the tables-->
    <xsl:template match="//fs[@type]">
        <div class="table-scroll">
            <table class="styled-table">
                <xsl:apply-templates/>
            </table>
        </div>
    </xsl:template>
    <xsl:template match="//f[@name='row']">
        <tr>
            <xsl:apply-templates/>
        </tr>
    </xsl:template>
    
    <xsl:template match="//f[@name='col']">
        <td>
            <xsl:apply-templates/>
        </td>
    </xsl:template>
    
    <!--nrg: changes TEI bolding to HTML bolding-->
    <xsl:template match="emph[@rend='bold']">
        <strong>
            <xsl:apply-templates/>
        </strong>
    </xsl:template>
    
    <!--nrg: changes TEI <label> to HTML <h1> for headers,
            also adds in the link to return to the TOC-->
    <xsl:template match="label">
        <h1>
            <xsl:apply-templates/>
        </h1>
        <a href="toc.html#{parent::div/@n}">Back to TOC</a>
    </xsl:template>
    
    <!--nrg: changes TEI lists to HTML unordered lists-->
    <xsl:template match="list">
        <ul>
            <xsl:apply-templates/>
        </ul>
    </xsl:template>
    <xsl:template match="item">
        <li>
            <xsl:apply-templates/>
        </li>
    </xsl:template>
    
    <!-- ebb: Find the gloss item elements -->
    <xsl:variable name="glossItems" as="element()+" select="$glossary//item/list/item"/>
    
    <xsl:template match="rs">
        <!--nrg: This is the HTML structure of a tooltip-->
        <span class="{concat(current()/substring-after(current()/@type, '#'), ' tooltip-trigger')}">
            <xsl:variable name="matchingGloss" as="element()+" select="$glossary//item/list/item[@xml:id = substring-after(current()/@ref, '#')]"/>
            <a class="tooltip" href="content/players-handbook.pdf#page={$matchingGloss/(@n + 1)}"> <!--nrg: this links to the matching page in the handbook. will maybe get a dedicated page in the future -->
                <xsl:apply-templates/> <!--nrg: matching string, text that contains the tooltip-->
            </a> 
            <span class="tt-frame">
                <span class="tt-cont">
                    <xsl:value-of select="$matchingGloss/p[@ana = '#tto']"/><br/> <!--nrg: content of the tooltip-->
                    <span class="tt-desc">
                        Category: <xsl:value-of select="$glossary//list[@xml:id = substring-after(current()/@type, '#')]/../preceding-sibling::label[1]"/> | <!--nrg: category description-->
                        Page: <xsl:value-of select="$matchingGloss/@n"/> | <!--nrg: page number(s) of tooltip text-->
                        Coded by: <xsl:value-of select="$glossary//item/list/item[@xml:id = substring-after($matchingGloss/@resp, '#')]/preceding-sibling::label[1]"/><!--nrg: encoder info, should find in glossary later-->
                    </span>
                </span>
            </span>
        </span>
    </xsl:template>
    
</xsl:stylesheet>
