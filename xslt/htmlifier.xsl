<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0" xmlns="http://www.w3.org/1999/xhtml"
    version="3.0">

    <xsl:output method="xhtml" html-version="5" omit-xml-declaration="yes" include-content-type="no"
        indent="yes"/>

    <!--nrg: generates each HTML page using the shared template-->
    <xsl:template match="/">
        <xsl:result-document href="../docs/classes.html">
            <xsl:call-template name="page-shell">
                <xsl:with-param name="page-title"
                    select="'Classes - AD&amp;D 1e Player''s Handbook'"/>
                <xsl:with-param name="content">
                    <xsl:apply-templates mode="classes" select="//body/div[@n = 'classes']"/>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:result-document>

        <xsl:result-document href="../docs/races.html">
            <xsl:call-template name="page-shell">
                <xsl:with-param name="page-title" select="'Races - AD&amp;D 1e Player''s Handbook'"/>
                <xsl:with-param name="content">
                    <xsl:apply-templates mode="races" select="//body/div[@n = 'races']"/>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:result-document>

        <xsl:result-document href="../docs/index.html">
            <xsl:call-template name="page-shell">
                <xsl:with-param name="page-title" select="'Home - AD&amp;D 1e Player''s Handbook'"/>
                <xsl:with-param name="content">
                    <xsl:apply-templates mode="index" select="//body/div[@n = 'index']"/>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:result-document>
    </xsl:template>

    <!--nrg: reusable HTML shell with the header and navbar-->
    <xsl:template name="page-shell">
        <xsl:param name="page-title" select="'AD&amp;D 1e Player''s Handbook'"/>
        <xsl:param name="content" as="node()*"/>

        <html>
            <head>
                <title>
                    <xsl:value-of select="$page-title"/>
                </title>
                <link rel="icon" type="image/png" sizes="32x32" href="content/icon.png"/>
                <meta charset="UTF-8"/>
                <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
                <link rel="stylesheet" type="text/css" href="style.css"/>
                <script type="text/javascript" src="script.js" defer="defer"/>
            </head>
            <body class="no-transition">
                <div class="text-frame">
                    <header>
                        <h1 class="header">Guide to the Advanced Dungeons &amp; Dragons First
                            Edition Player's Handbook</h1>
                        <h2 class="header">Created by <span title="doofus">Dash Geiser</span>, Rayne
                            Robertson, and Nick Grundman for DIGIT 110 at PSU Behrend</h2>
                    </header>
                </div>
                <div class="text-frame navbar">
                    <header>
                        <nav>
                            <a href="index.html">home</a> | <a href="classes.html">classes</a> | <a
                                href="races.html">races</a>
                        </nav>
                    </header>
                </div>
                <xsl:sequence select="$content"/>
                    <div class="text-frame">
                        <footer>
                        <a href="https://dashgei.github.io/AdvancedDungeonsAndDragonsProject/">Guide to the AD&amp;D 1e Player's Handbook</a> © 2026   by 
                        <a href="https://github.com/DashGei">Dash Geiser</a>, <a href="https://github.com/raynerobertson">Rayne Robertson</a>, and <a href="https://codeberg.org/nickGru">Nick Grundman</a> is licensed under
                        <a href="https://creativecommons.org/licenses/by-nc-sa/4.0/">CC BY-NC-SA
                            4.0</a><img src="https://mirrors.creativecommons.org/presskit/icons/cc.svg"
                                alt="" style="max-width: 1em;max-height:1em;margin-left: .2em;"/><img
                                    src="https://mirrors.creativecommons.org/presskit/icons/by.svg" alt=""
                                    style="max-width: 1em;max-height:1em;margin-left: .2em;"/><img
                                        src="https://mirrors.creativecommons.org/presskit/icons/nc.svg" alt=""
                                        style="max-width: 1em;max-height:1em;margin-left: .2em;"/><img
                                            src="https://mirrors.creativecommons.org/presskit/icons/sa.svg"
                                            alt="" style="max-width: 1em;max-height:1em;margin-left: .2em;"
                                        />
                        </footer>
                    </div>
            </body>
        </html>
    </xsl:template>


    <!--nrg: accessing the glossary-->
    <xsl:variable name="glossary" as="document-node()" select="doc('../markup/glossary.xml')"/>

    <!-- ebb: Find the gloss item elements -->
    <xsl:variable name="glossItems" as="element()+" select="$glossary//item/list/item"/>

    <!--nrg: these templates are unique to index.html-->
    <!--nrg: turns the index div in content.xml into a readable HTML page-->
    <xsl:template match="div[@n = 'index']" mode="index">
        <xsl:apply-templates mode="#current"/>
    </xsl:template>
    <xsl:template match="div" mode="index">
        <figure>
            <div class="text-frame" id="{@n}">
                <!--nrg: uses content-cols if not the table of contents or handbook-->
                <xsl:if test="not(current()/@n eq 'tocgfd' or current()/@n eq 'handbook')">
                    <div class="content-cols">
                        <xsl:apply-templates mode="#current"/>
                    </div>
                </xsl:if>
                <!--nrg: uses content instead of content-cols for the table of contents and handbook-->
                <xsl:if test="current()/@n eq 'tocgfd' or current()/@n eq 'handbook'">
                    <div class="content">
                        <xsl:apply-templates mode="#current"/>
                    </div>
                </xsl:if>
            </div>
        </figure>
    </xsl:template>

    <!--nrg: changes TEI <label> to HTML <h1> for headers and centers it in a div-->
    <xsl:template match="label" mode="index">
        <div class="centered">
            <h1>
                <xsl:apply-templates/>
            </h1>
        </div>
    </xsl:template>

    <!--nrg: changes TEI <graphic> to HTML <img>-->
    <xsl:template match="graphic" mode="#all">
        <!--nrg: not sure why this doesn't work if mode index, but it shouldn't be a problem if it's in all-->
        <div class="centered">
            <img src="{@url}"/>
        </div>
    </xsl:template>

    <!--nrg: changes TEI <ref> to HTML <a href="">-->
    <xsl:template match="ref" mode="#all">
        <a href="{./@source}">
            <xsl:apply-templates/>
        </a>
    </xsl:template>

    <!--nrg: transforms the <figure type="toc"/> into the full table of contents for both classes and races-->
    <xsl:template mode="index" match="figure[@type = 'toc']">
        <table>
            <tr>
                <th><h1>Classes</h1></th>
            </tr>
            <xsl:apply-templates mode="toc" select="//body/div[@n = 'classes']/div"/>
        </table>
        <!--nrg: this split guarantees that content-cols will put the classes table on the left and the races on the right-->
        <table>
            <tr>
                <th><h1>Races</h1></th> <!--nrg: needs to be in the table so it doesn't get disjointed-->
            </tr>
            <xsl:apply-templates mode="toc" select="//body/div[@n = 'races']/div"/>
        </table>
        
    </xsl:template>

    <!--nrg: transforms the <figure type="handbook"/> into the iframe for the player's handbook-->
    <xsl:template mode="index" match="figure[@type = 'handbook']">
        <iframe src="./content/players-handbook.pdf"/>
    </xsl:template>

    <!--nrg: creates the table of contents, its links, and populates with tooltip data-->
    <!--nrg: classes table of contents-->
    <xsl:template match="div[@n = 'classes']/div" mode="toc">
        <xsl:variable name="currentDiv" as="element(div)" select="current()"/>
        <tr>
            <td>
                <a class="toc" href="classes.html#{@n}" id="{lower-case(current()/@n)}">
                    <!--nrg: returns the id of each class with the first letter uppercased-->
                    <xsl:value-of select="concat(upper-case(substring(@n, 1, 1)), substring(@n, 2))"
                    />
                </a>
                <p/>
                <!--nrg: doesn't work as a <br/> for some reason???-->
                <div class="content">
                    <table class="styled-table">
                        <tr>
                            <th>Tooltip</th>
                            <th>Count (Total: <xsl:value-of select="descendant::rs => count()"
                                />)</th>
                        </tr>
                        <xsl:for-each
                            select="distinct-values(descendant::rs/text() ! normalize-space() ! lower-case(.))">
                            <xsl:sort
                                select="$currentDiv//rs[lower-case(normalize-space(text())) eq current()] => count()"
                                data-type="number" order="descending"/>
                            <tr>
                                <td>
                                    <xsl:value-of select="lower-case(current())"/>
                                </td>
                                <td>
                                    <xsl:value-of
                                        select="$currentDiv//rs[lower-case(normalize-space(text())) eq current()] => count()"
                                    />
                                </td>
                            </tr>
                        </xsl:for-each>
                    </table>
                </div>
                <br/>
            </td>
        </tr>
    </xsl:template>

    <!--nrg: races table of contents-->
    <xsl:template match="div[@n = 'races']/div" mode="toc">
        <xsl:variable name="currentDiv" as="element(div)" select="current()"/>
        <tr>
            <td>
                <a class="toc" href="races.html#{@n}" id="{lower-case(current()/@n)}">
                    <!--nrg: returns the id of each class with the first letter uppercased-->
                    <xsl:value-of select="concat(upper-case(substring(@n, 1, 1)), substring(@n, 2))"
                    />
                </a>
                <p/>
                <!--nrg: doesn't work as a <br/> for some reason???-->
                <div class="content">
                    <table class="styled-table">
                        <tr>
                            <th>Tooltip</th>
                            <th>Count (Total: <xsl:value-of select="descendant::rs => count()"
                                />)</th>
                        </tr>
                        <xsl:for-each
                            select="distinct-values(descendant::rs/text() ! normalize-space() ! lower-case(.))">
                            <xsl:sort
                                select="$currentDiv//rs[lower-case(normalize-space(text())) eq current()] => count()"
                                data-type="number" order="descending"/>
                            <tr>
                                <td>
                                    <xsl:value-of select="lower-case(current())"/>
                                </td>
                                <td>
                                    <xsl:value-of
                                        select="$currentDiv//rs[lower-case(normalize-space(text())) eq current()] => count()"
                                    />
                                </td>
                            </tr>
                        </xsl:for-each>
                    </table>
                </div>
                <br/>
            </td>
        </tr>
    </xsl:template>

    <!--nrg: these templates are specific to classes.html and races.html-->
    <!--nrg: separates page into a new <figure> for every <div>, each with its own title-->
    <xsl:template match="div[@n = 'classes']" mode="classes">
        <xsl:apply-templates mode="#current"/>
    </xsl:template>

    <xsl:template match="div" mode="classes">
        <figure>
            <div class="text-frame" id="{@n}">
                <div class="content-cols">
                    <xsl:apply-templates mode="#current"/>
                </div>
            </div>
        </figure>
    </xsl:template>

    <xsl:template match="div[@n = 'races']" mode="races">
        <xsl:apply-templates mode="#current"/>
    </xsl:template>

    <xsl:template match="div" mode="races">
        <figure>
            <div class="text-frame" id="{@n}">
                <div class="content-cols">
                    <xsl:apply-templates mode="#current"/>
                </div>
            </div>
        </figure>
    </xsl:template>

    <!-- nrg: changes TEI <label> to HTML <h1> for headers and adds Back to TOC-->
    <xsl:template match="label" mode="classes races">
        <h1>
            <xsl:apply-templates/>
        </h1>
        <a href="index.html#{parent::div/@n}">Back to TOC</a>
    </xsl:template>

    <!--nrg: all of these are not specific to any one page, thus they require mode="#all"-->
    <!--nrg: adds in the body of the text -->
    <xsl:template match="p" mode="#all">
        <p>
            <xsl:apply-templates/>
        </p>
    </xsl:template>

    <!--nrg: wraps the tables with basic formatting-->
    <xsl:template match="fs[@type = 'table']" mode="#all">
        <div class="table-scroll">
            <table class="styled-table">
                <xsl:apply-templates/>
            </table>
        </div>
    </xsl:template>

    <!--nrg: rows within the table-->
    <xsl:template match="f[@name = 'row']" mode="#all">
        <tr>
            <xsl:apply-templates/>
        </tr>
    </xsl:template>

    <!--nrg: only the first row within the table, is a header-->
    <xsl:template match="f[@name = 'row'][1]/fs/f[@name = 'col']" mode="#all">
        <th>
            <xsl:apply-templates/>
        </th>
    </xsl:template>

    <!--nrg: every other row in the table-->
    <xsl:template match="f[@name = 'row'][position() gt 1]/fs/f[@name = 'col']" mode="#all">
        <td>
            <xsl:apply-templates/>
        </td>
    </xsl:template>

    <!--nrg: changes TEI bolding to HTML bolding-->
    <xsl:template match="emph[@rend = 'bold']" mode="#all">
        <strong>
            <xsl:apply-templates/>
        </strong>
    </xsl:template>

    <!--nrg: changes TEI bolding to HTML bolding-->
    <xsl:template match="emph[@rend = 'italics']" mode="#all">
        <span class="italic">
            <xsl:apply-templates/>
        </span>
    </xsl:template>

    <!--nrg: changes TEI lists to HTML lists depending on their type-->
    <xsl:template match="list" mode="#all">
        <xsl:if test="./@type = 'unordered'">
            <ul>
                <xsl:apply-templates/>
            </ul>
        </xsl:if>
        <xsl:if test="./@type = 'numeric'">
            <ol type="1" start="{./@n}">
                <xsl:apply-templates/>
            </ol>
        </xsl:if>
        <xsl:if test="./@type = 'alpha'">
            <ol type="a" start="{./@n}">
                <xsl:apply-templates/>
            </ol>
        </xsl:if>
    </xsl:template>
    <xsl:template match="item" mode="#all">
        <li>
            <xsl:apply-templates/>
        </li>
    </xsl:template>

    <xsl:template match="rs" mode="#all">
        <!--nrg: This is the HTML structure of a tooltip-->
        <span class="{concat(current()/substring-after(current()/@type, '#'), ' tooltip-trigger')}">
            <xsl:variable name="matchingGloss" as="element()?"
                select="$glossary//item/list/item[@xml:id = substring-after(current()/@ref, '#')]"/>
            <a class="tooltip" href="content/players-handbook.pdf#page={$matchingGloss/(@n + 1)}">
                <!--nrg: this links to the matching page in the handbook. will maybe get a dedicated page in the future -->
                <xsl:apply-templates/>
                <!--nrg: matching string, text that contains the tooltip-->
            </a>
            <span class="tt-frame">
                <span class="tt-cont">
                    <xsl:value-of select="$matchingGloss/p[@ana = '#tto']"/>
                    <br/>
                    <!--nrg: content of the tooltip-->
                    <span class="tt-desc"> Category: <xsl:value-of
                            select="$glossary//list[@xml:id = substring-after(current()/@type, '#')]/../preceding-sibling::label[1]"
                        /> | <!--nrg: category description--> Page: <xsl:value-of
                            select="$matchingGloss/@n"/> |
                        <!--nrg: page number(s) of tooltip text--> Coded by: <xsl:value-of
                            select="$glossary//item/list/item[@xml:id = substring-after($matchingGloss/@resp, '#')]/preceding-sibling::label[1]"
                        /><!--nrg: encoder info, should find in glossary later-->
                    </span>
                </span>
            </span>
        </span>
    </xsl:template>

</xsl:stylesheet>
