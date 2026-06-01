/**
* Test class for MA_EmailIntegrationResponseGenerator 
*/
/**********************************************************************************************************************
* @author Accenture
* @date 26-Feb-2018
* @description - This test class is written for MA_EmailIntegrationResponseGenerator 
**********************************************************************************************************************/

@isTest
global class MA_EmailIntegrationResponseGenerator implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest request) {
        
        list<MA_WCA_Integration__mdt> wcaList = [SELECT Client_Id__c,Client_Secret__c,
                                                 OAuth_URL__c,Refresh_Token__c,XML_API_URL__c,
                                                 JitterBit_Endpoint__c, Max_Files__c
                                                 FROM MA_WCA_Integration__mdt
                                                 WHERE DeveloperName = 'MA_WCA_Credentials' limit 1];
        
        //System.assertEquals('https://api6.ibmmarketingcloud.com/XMLAPI', request.getEndpoint());
        System.assertEquals('POST', request.getMethod());
        // Create a fake response
        HttpResponse response = new HttpResponse();
        if(request.getEndpoint().containsIgnoreCase(wcaList[0].OAuth_URL__c)){
            //HttpResponse response = new HttpResponse();
            String json = '{'+
                '\"access_token\": \"aWLxPoi0ImiUYIl7ZhqcHJeFFw4ONcNx_pemJV8eC84YS1\",'+
                '\"token_type\": \"bearer\",'+
                ' \"refresh_token\": \"rx4zauXDczPNGlaoFTvmHw0tuaX2Ow9yiDzSAjF9doGkS1\",'+
                ' \"expires_in\": 14399'+
                '}';
            response.setHeader('Content-Type','application/x-www-form-urlencoded');
            response.setBody(json);
            response.setStatusCode(200);
            
            
        }
        
        else if(request.getEndpoint().containsIgnoreCase(wcaList[0].XML_API_URL__c)){
            
            
            
            string str = '';
            str+= '<Envelope>';
            str+='    <Body>';
            str+='        <RESULT>';
            str+='            <SUCCESS>TRUE</SUCCESS>';
            str+='            <HTMLBody>';
            str+='<![CDATA[';
            str+='<!DOCTYPE html PUBLIC \"-//W3C//DTD XHTML 1.0 Transitional//EN\" \"http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd\">';
            str+='                <html>';
            str+='                    <head>';
            str+='                        <title></title>';
            str+='                        <base target="_blank" />';
            str+='                        <meta content="text/html; charset=utf-8" http-equiv="Content-Type"/>';
            str+='                        <style type="text/css">* {';
            str+='			padding: 0px;';
            str+='			margin:0px;';
            str+='			}';
            str+='			table {border-collapse: collapse;}';
            str+='			.msoFix {';
            str+='			mso-table-lspace:-1pt;';
            str+='			mso-table-rspace:-1pt;';
            str+='			}';
            str+='';
            str+='			a:visited { color: #266baf; !important; }	';		
            str+='			';
            str+='			@media only screen and (max-width: 622px)  {		';	
            str+='				.nopad { padding:0px 0px 0px 0px !important;}';
            str+='			}';
            str+='	</style>';
            str+='                    </head>';
            str+='                    <body style="background-color:#f1f1f1; margin:0; padding:0; text-align:left; -webkit-text-size-adjust:none;" topmargin="0">';
            str+='                        <span style="font-size:0;color:#f1f1f1;display:none">';
            str+='                            <!-- preheader here -->'; 
            str+='                        </span>';
            str+='                        <div style="background-color:#f1f1f1;">';
            str+='                            <table bgcolor="#f1f1f1" border="0" cellpadding="0" cellspacing="0" height="100%" width="100%">';
            str+='                                <tr>';
            str+='                                    <td align="center" height="100%" valign="top" width="100%">';
            str+='                                        <!-- logo + top bar -->';
            str+='                                        <table align="center" bgcolor="#f1f1f1" border="0" cellpadding="0" cellspacing="0" width="100%">';
            str+='                                            <tr>';
            str+='                                                <!--[if (gte mso 9)|(IE)]>';
            str+='                                                <td>';
            str+='                                                    <table cellspacing="0" cellpadding="0" width="600" border="0" align="center">';
            str+='                                                        <tr>';
            str+='                                                            <![endif]-->';
            str+='                                                            <td align="center" class="nopad" style="padding:20px 0px 0px 0px;" valign="top" width="100%">';
            str+='                                                                <table bgcolor="#192229" border="0" cellpadding="0" cellspacing="0" style="max-width:600px;" width="100%">';
            str+='                                                                    <tr>';
            str+='                                                                        <td align="left">';
            str+='                                                                            <table border="0" cellpadding="0" cellspacing="0" width="100%">';
            str+='                                                                                <tr>';
            str+='                                                                                    <td style="padding:20px 0px 20px 20px;">';
            str+='                                                                                        <img alt="Royal Arena" border="0"  src="http://files.emailnova.com/2017/12/royalarena/top.png" style="display: block; padding: 0; border: 0; color: #ffffff; text-decoration: none;  font-family: Arial,sans-serif; font-size: 14x; font-weight: bold;" />';
            str+='                                                                                    </td>';
            str+='                                                                                </tr>';
            str+='                                                                            </table>';
            str+='                                                                        </td>';
            str+='                                                                        <td align="right" style="padding:0px 0px 0px 10px;">';
            str+='                                                                            <img alt="TDC Erhverv" border="0"  src="http://tdcmarketing.dk/000040_mailmanager/mailfiles/2017/2017template/logo.jpg" style="display: block; padding: 0; border: 0; color: #ffffff; text-decoration: none;  font-family: Arial,sans-serif; font-size: 14px; font-weight: bold;" width="148" />';
            str+='                                                                        </td>';
            str+='                                                                    </tr>';
            str+='                                                                </table>';
            str+='                                                            </td>';
            str+='                                                            <!--[if (gte mso 9)|(IE)]>';
            str+='';										
            str+='                                                        </tr>';
            str+='                                                    </table>';
            str+='                                                </td>';
            str+='                                                <![endif]-->';
            str+='';					
            str+='                                            </tr>';
            str+='                                        </table>';
            str+='                                        <!-- /logo + top bar -->';
            str+='                                        <!-- body -->';
            str+='                                        <table align="center" bgcolor="#f1f1f1" border="0" cellpadding="0" cellspacing="0" width="100%">';
            str+='                                            <tr>';
            str+='                                                <!--[if (gte mso 9)|(IE)]>';
            str+='                                                <td>';
            str+='                                                    <table cellspacing="0" cellpadding="0" width="600" border="0" align="center">';
            str+='                                                        <tr>';
            str+='                                                            <![endif]-->';
            str+='                                                            <td align="center" valign="top" width="100%">';
            str+='                                                                <table bgcolor="#ffffff" border="0" cellpadding="0" cellspacing="0" style="max-width:600px;" width="100%">';
            str+='                                                                    <!-- img -->';
            str+='                                                                    <tr>';
            str+='                                                                        <td align="center" style="padding:0px 0px 0px 0px;">';
            str+='                                                                            <img border="0"  src="http://files.emailnova.com/2017/12/royalarena/9396_Reminder_mail_600x200.jpg" style="width: 100%; max-width: 600px; font-family: sans-serif; color: #ffffff; font-size: 20px; display: block; border: 0px;" width="600" />';
            str+='                                                                        </td>';
            str+='                                                                    </tr>';
            str+='                                                                    <!-- text -->';
            str+='                                                                    <tr>';
            str+='                                                                        <td align="left">';
            str+='                                                                            <table bgcolor="#ffffff" border="0" cellpadding="0" cellspacing="0" style="max-width:520px;" width="100%">';
            str+='                                                                                <tr>';
            str+='                                                                                    <td align="left" style="padding:20px 20px 0px 20px; font-size:13px; line-height:16px;">';
            str+='                                                                                        <!--[if (gte mso 9)|(IE)]>';
            str+='                                                                                        <table cellspacing="0" cellpadding="0" width="480" border="0" align="left">';
            str+='                                                                                            <tr>';
            str+='                                                                                                <td>';
            str+='                                                                                                    <![endif]-->';
            str+='                                                                                                    <span style="font-family:Verdana, Geneva, sans-serif; font-size:13px; line-height:16px; color:#000000;"> Tak for din tilmelding!';
            str+='                                                                                                        <br />';
            str+='                                                                                                        <br />';
            str+='												Vi glæder os til at byde dig velkommen til et brag af et arrangement i Royal Arena den 20. januar. Før det går løs, har vi nogle praktiske bemærkninger, så du får mest muligt ud af eftermiddagen og aftenen.';
            str+='                                                                                                        <br />';
            str+='                                                                                                        <br />';
            str+='												Du får en kode fra Ticketmaster sendt til denne mail, så du kan downloade dine billetter. Da du er inviteret til vores VIP-arrangement, er det vigtigt, at du ikke går til den indgang, der står på dine billetter. Vi ses i stedet:';
            str+='                                                                                                        <br />';
            str+='                                                                                                        <br />';
            str+='                                                                                                        <strong>Klokken 15.30 ved Indgang V2</strong>';
            str+='                                                                                                        <br />';
            str+='                                                                                                        <br />';
            str+='												Her tager vi imod dig og guider dig videre til loungen, hvor du og din gæst får et inspirerende indlæg om digitalisering ved koncerndirektør Marina Lønning. Vi runder af med lette anretninger og mulighed for networking, før det går løs på scenen med Thomas Helmig, Tina Dickow og Mads Langer!';
            str+='                                                                                                        <br />';
            str+='                                                                                                        <br />';
            str+='												Endnu engang tak for din tilmelding &ndash; vi ses den 20. januar.';
            str+='                                                                                                        <br />';
            str+='                                                                                                        <br />';
            str+='												Venlig hilsen';
            str+='                                                                                                        <br />';
            str+='												TDC Erhverv';
            str+='                                                                                                    </span>';
            str+='                                                                                                    <!--[if (gte mso 9)|(IE)]>';
            str+='                                                                                                </td>';
            str+='                                                                                            </tr>';
            str+='                                                                                        </table>';
            str+='                                                                                        <![endif]-->';
            str+='                                                                                    </td>';
            str+='                                                                                </tr>';
            str+='                                                                            </table>';
            str+='                                                                        </td>';
            str+='                                                                    </tr>';
            str+='                                                                    <!-- \'padding\' -->';
            str+='                                                                    <tr>';
            str+='                                                                        <td align="center" height="15" style="padding:0px 0px 0px 0px;">';
            str+='                                                                            <span style="font-size:0px;">&nbsp;</span>';
            str+='                                                                        </td>';
            str+='                                                                    </tr>';
            str+='                                                                </table>';
            str+='                                                            </td>';
            str+='                                                            <!--[if (gte mso 9)|(IE)]>';
            str+='	';									
            str+='                                                        </tr>';
            str+='                                                    </table>';
            str+='                                                </td>';
            str+='                                                <![endif]-->';
            str+='';					
            str+='                                            </tr>';
            str+='                                        </table>';
            str+='                                        <!-- /body -->';
            str+='                                        <!-- unsub&legal-->';
            str+='                                        <table align="center" border="0" cellpadding="0" cellspacing="0" width="100%">';
            str+='                                            <tr>';
            str+='                                                <!--[if (gte mso 9)|(IE)]>';
            str+='                                                <td>';
            str+='                                                    <table cellspacing="0" cellpadding="0" width="600" border="0" align="center">';
            str+='                                                        <tr>';
            str+='                                                            <![endif]-->';
            str+='                                                            <td align="center" style="padding-bottom:10px;" valign="top">';
            str+='                                                                <table align="center" bgcolor="#192229" border="0" cellpadding="0" cellspacing="0" class="nopad" style="max-width:600px;" width="100%">';
            str+='                                                                    <tr>';
            str+='                                                                        <td align="left" style="padding:5px 20px 5px 20px;">';
            str+='                                                                            <span style="font-family:Verdana, Geneva, sans-serif; font-size:9px; line-height:10px; color:#90979b;"> Copyright &copy; 2018 TDC &middot;'; 
            str+='                                                                                <a href="http://erhverv.tdc.dk" name="Erhverv_tdc_dk" style="color:#90979b" >tdc.dk/erhverv</a> &middot;';
            str+='                                                                                <a href="http://links.mkt61.net/ui/modules/display/previewOptOut.jsp" name="Afmeld" style="color:#90979b" xt="LPWEBFORMOPTOUT" xtwebform="2452709">Afmeld</a>';
            str+='                                                                            </span>';
            str+='                                                                        </td>';
            str+='                                                                        <td align="right" style="padding:2px 0px 2px 0px;">';
            str+='                                                                            <a href="https://www.linkedin.com/company/tdc" name="www_linkedin_com_company_tdc" target="_blank" >';
            str+='                                                                                <img alt="Følg os på LinkedIn" border="0" height="30"  src="http://tdcmarketing.dk/000040_mailmanager/mailfiles/PeterRytter/template/linkedin.png" style="display: block; border: 0; color: #000000; text-decoration: none;  font-family: Arial,sans-serif; font-size: 12px; font-weight: normal;" width="95" />';
            str+='                                                                            </a>';
            str+='                                                                        </td>';
            str+='                                                                    </tr>';
            str+='                                                                </table>';
            str+='                                                            </td>';
            str+='                                                            <!--[if (gte mso 9)|(IE)]>';
            str+='';										
            str+='                                                        </tr>';
            str+='                                                    </table>';
            str+='                                                </td>';
            str+='                                                <![endif]-->';
            str+='';
            str+='                                            </tr>';
            str+='                                        </table>';
            str+='                                        <!-- /unsub&legal -->';
            str+='                                    </td>';
            str+='                                </tr>';
            str+='                            </table>';
            str+='                        </div>';
            str+='                    </body></html>';
            str+=']]>';
            str+='</HTMLBody>';
            str+='                <AOLBody/>';
            str+='                <TextBody/>';
            str+='                <SpamScore> Score is: 0.7/5.0>';
            str+=' ---- ---------------------- --------------------------------------------------';
            str+=' 0.0 MIME_HTML_MOSTLY       BODY: Multipart message mostly text/html MIME';
            str+=' 0.0 HTML_MESSAGE           BODY: HTML included in message';
            str+=' 0.7 MPART_ALT_DIFF         BODY: HTML and text parts are different';
            str+='';
            str+='</SpamScore>';
            str+='            </RESULT>';
            str+='        </Body>';
            str+='    </Envelope>';
            response.setBody(str);
            response.setHeader('Content-Type', 'text/xml;charset=utf-8');
            response.setStatusCode(200); 
        }
        else if(request.getEndpoint().containsIgnoreCase(wcaList[0].JitterBit_Endpoint__c)){
            
            response.setBody(null);
            response.setHeader('Content-Type','text/csv');
            response.setStatusCode(202);
            response.setStatus('Accepted');
            
        }
        return response;
    }
}