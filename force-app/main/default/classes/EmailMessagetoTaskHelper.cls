/****************************************************************************************************************
* Author     : Chaitali Mistry
* Date       : 24 June, 2025
* Purpose    : Helper Class for BatchEmailArchiveToTask class. Helps to convert HTMLBody from EmailMessage to a Task
* Test Class : BatchEmailArchiveToTaskTest.
* Modification Logs :
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------

***************************** *****************************************************************************************/

public class EmailMessagetoTaskHelper {
    

 /* @description : Converts HTMLBody of email message to plaintext
 * @param        : String of HTMLBody
 * @return       : String of Plaintext
 * @author       : Chaitali Mistry
 */

    public static String convertHtmlToPlainText(String html) {
        if (String.isBlank(html)) {
            return '';
        }

        // Step 1: Convert HTML tables into readable plain text
        html = extractAndFormatTables(html);

        // Remove all <img> tags (images do not contribute to text)
        // Preserve links: Convert <a href="URL">Text</a> to "Text (URL)"
        // Case 1: Image inside a link — replace with label
        html = html.replaceAll(
            '<a\\s+href="([^"]+)"[^>]*>\\s*<img[^>]*?>\\s*</a>',
            '[Image link] ($1)'
        );

        // Case 2: Text links — replace normally
        html = html.replaceAll(
            '<a\\s+href="([^"]+)"[^>]*>(.*?)</a>',
            '$2 ($1)'
        );
        html = html.replaceAll('<img[^>]*>', '');
        html = html.replaceAll('(?i)(?=<b>Fra:</b>)', '\n---------------------------------------------------\n');

        // Remove block-level elements (like <div>, <span>, <table>, etc.)
        html = html.replaceAll('<(div|span|table|thead|tbody|tr|th|td|style|head|footer|header|section|article|aside)[^>]*>', '');
        html = html.replaceAll('</(div|span|table|thead|tbody|tr|th|td|style|head|footer|header|section|article|aside)>', '');

        // Preserve line breaks and formatting
        html = html.replaceAll('<br\\s*/?>', '\n');
        html = html.replaceAll('</p>', '\n');
        html = html.replaceAll('</li>', '\n');
        html = html.replaceAll('<li>', '- ');
        html = html.replaceAll('</h[1-6]>', '\n');


        // Remove HTML entities
        html = html.replaceAll('&nbsp;', ' ');
        html = html.replaceAll('&tr;', '');
        html = html.replaceAll('\\n', '\n');




        // Preserve bold and italic by adding markers
        html = html.replaceAll('<b>(.*?)</b>', '*$1*');
        html = html.replaceAll('<strong>(.*?)</strong>', '*$1*');
        html = html.replaceAll('<i>(.*?)</i>', '_$1_');
        html = html.replaceAll('<em>(.*?)</em>', '_$1_');

        // Remove all remaining HTML tags
        html = html.replaceAll('<[^>]+>', '');

        // Decode HTML entities (&amp; → &, etc.)
        //html = EncodingUtil.urlDecode(html, 'UTF-8').trim();

        // Normalize whitespace and newlines
        html = html.replaceAll('[\\r\\n]+', '\n');
        html = html.replaceAll('(?<=\\n)\\n+', '\n');
        html = html.replaceAll('(?m)^[ \\t]*\\r?\\n', '\n');
        html = html.replaceAll('\\n{2,}', '\n\n');

        html = html.replaceAll('\\)http', ') http');
        html = html.replaceAll('p\\{[^}]*\\}', '');
        html = html.replaceAll('[\\n\\r]{3,}', '\n\n');

        html = html.replaceAll('&aelig;', 'æ');
        html = html.replaceAll('&AElig;', 'Æ');
        html = html.replaceAll('&oslash;', 'ø');
        html = html.replaceAll('&Oslash;', 'Ø');
        html = html.replaceAll('&aring;', 'å');
        html = html.replaceAll('&Aring;', 'Å');
        html = html.replaceAll('&quot;', '"');
        html = html.replaceAll('&amp;', '&');
        html = html.replaceAll('&lt;', '<');
        html = html.replaceAll('&gt;', '>');
        html = html.replaceAll('&nbsp;', ' ');


        // Trim each line
        List < String > lines = html.split('\n');
        for (Integer i = 0; i < lines.size(); i++) {
            lines[i] = lines[i].trim();
        }
        html = String.join(lines, '\n');



        return html;
    }
 /* @description : Helper to HTML body converter.Handles Table format in the HTML Body
 * @param        : String of HTMLBody
 * @return       : String of Plaintext
 */
    private static String extractAndFormatTables(String html) {
        Pattern tablePattern = Pattern.compile('<table[^>]*>([\\s\\S]*?)</table>');
        Matcher tableMatcher = tablePattern.matcher(html);

        while (tableMatcher.find()) {
            String fullTable = tableMatcher.group(0);
            String tableContent = tableMatcher.group(1);

            Pattern rowPattern = Pattern.compile('<tr[^>]*>([\\s\\S]*?)</tr>');
            Matcher rowMatcher = rowPattern.matcher(tableContent);

            List < String > formattedRows = new List < String > ();

            while (rowMatcher.find()) {
                String rowHtml = rowMatcher.group(1);

                // Match both <td> and <th> cells
                Pattern cellPattern = Pattern.compile('<t[dh][^>]*>([\\s\\S]*?)</t[dh]>');
                Matcher cellMatcher = cellPattern.matcher(rowHtml);

                List < String > cells = new List < String > ();
                while (cellMatcher.find()) {
                    String cellText = cellMatcher.group(1);
                    cellText = cellText.replaceAll('<[^>]*>', ''); // Strip nested tags
                    cellText = cellText.replaceAll('&nbsp;', ' ').trim();
                    if (!String.isBlank(cellText)) {
                        cells.add(cellText);
                    }
                }

                if (!cells.isEmpty()) {
                    formattedRows.add(String.join(cells, ' | '));
                }
            }

            String plainTable = String.join(formattedRows, '\n');
            html = html.replace(fullTable, plainTable);
        }

        return html;
    }
}