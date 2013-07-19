//
//  Sharing.m
//  Speakermate
//
//  Created by Alexander Troitsky on 28.06.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "Sharing.h"

@implementation Sharing
@synthesize broadcastTitleString,
            //audioTitleString,
            soundFilePath;

-(NSString *) formatTime:(NSUInteger) sec
{
    int null = 0;
    NSUInteger h = sec / 3600;
    NSUInteger m = (sec / 60) % 60;
    NSUInteger s = sec % 60;
    
    NSString *formattedTime;
    
    formattedTime = [NSString stringWithFormat:@"%u:%02u:%02u", h, m, s];
    if (h<10) {
        formattedTime = [NSString stringWithFormat:@"%i%u:%02u:%02u", null, h, m, s];
    }
    return formattedTime;
}

-(NSString*) setMailSubject:(int) sharingType
{
    NSString *subjectString = @"";
    if (sharingType == SHARE_DATA_AUDIO) {
        subjectString = NSLocalizedString(@"Audio record from Speakermate",nil);
    }
    else if (sharingType == SHARE_DATA_VOTING) {
        subjectString = NSLocalizedString(@"Speakermate voting results",nil);
    }
    else if (sharingType == SHARE_DATA_FRIEND) {
        subjectString = @"Speakermate App";
    }
    else if (sharingType == SHARE_DATA_SUPPORT) {
        subjectString = @"Speakermate support";
    }
    return subjectString;
}

-(NSString*) setMailBody:(int) sharingType withAttachmentFileSize:(NSUInteger) fileSize
{
    NSString *bodyString = @"";
    if (sharingType == SHARE_DATA_AUDIO) {
        NSString *dateText = [[[[soundFilePath.lastPathComponent componentsSeparatedByString:@"_2"] objectAtIndex:1] componentsSeparatedByString:@"-"] objectAtIndex:0];
        NSString *fixedDateText = [NSString stringWithFormat:@"%@%@", @"2", dateText];
        
        NSDateFormatter *dateFormat = [[NSDateFormatter alloc] init];
        [dateFormat setDateFormat:@"yyyyMMddHHmmss"];
        NSDate *dateFormated = [dateFormat dateFromString:fixedDateText];
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateStyle:NSDateFormatterFullStyle];
        [dateFormatter setTimeStyle:NSDateFormatterShortStyle];
        
        NSString *title = NSLocalizedString(@"Audio record from Speakermate",nil);
        NSString *recordingName = NSLocalizedString(@"Title",nil);
        NSString *recordingDate = NSLocalizedString(@"Date",nil);
        NSString *recordingDuration = NSLocalizedString(@"Duration",nil);
        NSString *recordingFileSize = NSLocalizedString(@"File size",nil);
        
        NSString *currentNameString = [NSString stringWithFormat:@"%@", broadcastTitleString];
        NSString *formattedDateString = [NSString stringWithFormat:@"%@", [dateFormatter stringFromDate:dateFormated]];
        NSString *durationString = [[[[soundFilePath.lastPathComponent componentsSeparatedByString:@"-"] objectAtIndex:1] componentsSeparatedByString:@".wav"] objectAtIndex:0];
        NSString *formattedDurationString = [self formatTime:[durationString integerValue]];
        NSString *fileSizeString = [NSString stringWithFormat:@"%.2f", (float)(fileSize/1024)];
        
        // Compose body
        NSMutableString *emailBody = [[NSMutableString alloc] initWithString:@"<html><head><style>h4 { color:#1c64a5;}</style></head><body>"];
        [emailBody appendString:[NSString stringWithFormat:@"<h4><b>%@</b><br></h4>", title]];
        [emailBody appendString:[NSString stringWithFormat:@"<b>%@:</b> %@<br>", recordingName, currentNameString]];
        [emailBody appendString:[NSString stringWithFormat:@"<b>%@:</b> %@<br>", recordingDate, formattedDateString]];
        [emailBody appendString:[NSString stringWithFormat:@"<b>%@:</b> %@<br>", recordingDuration, formattedDurationString]];
        [emailBody appendString:[NSString stringWithFormat:@"<b>%@:</b> %@ Kb<br>", recordingFileSize, fileSizeString]];
        [emailBody appendString:@"</body></html>"];
        bodyString = emailBody;
    }
    
    else if (sharingType == SHARE_DATA_VOTING) {
        
        // Compose body
        bodyString = generatedHTMLString;
    }
    else if (sharingType == SHARE_DATA_FRIEND) {
        
        // Setup strings
        //NSString* appIconFilePath = [[NSBundle mainBundle] pathForResource:@"Icon" ofType:@"png"];
        NSString *appName = @"Speakermate";
        NSString *appDescription = NSLocalizedString(@"Voice broadcasting app for iOS",nil);
        NSString *appStoreLink = NSLocalizedString(@"View in App Store",nil);
        NSString *appFacebookLink = NSLocalizedString(@"Visit Facebook page",nil);
        
        // Compose body
        NSMutableString *emailBody = [[NSMutableString alloc] initWithString:@"<html><head><style>h3 { color:#1c64a5;}</style></head><body>"];      
        
        [emailBody appendString:[NSString stringWithFormat:@"<h3><b><font face=helvetica neue>%@</font></b></h3>", appName]];
        [emailBody appendString:[NSString stringWithFormat:@"<b>%@</b><br>", appDescription]];
        [emailBody appendString:[NSString stringWithFormat:@"<a href='http://www.appstore.com/Speakermate' target=''>%@</a><br>", appStoreLink]];
        [emailBody appendString:[NSString stringWithFormat:@"<a href='http://www.facebook.com/608144582553138' target=''>%@</a><br>", appFacebookLink]];
        [emailBody appendString:@"</body></html>"];
        bodyString = emailBody;
        
    }
    else if (sharingType == SHARE_DATA_SUPPORT) {
        bodyString = @"";
    }
    return bodyString;
}





-(void) generateHTML: (NSArray *) inputArray
{
    // Setup titles
    NSString *title = NSLocalizedString(@"Speakermate voting results",nil);
    NSString *titleString = NSLocalizedString(@"Title",nil);
    NSString *dateString = NSLocalizedString(@"Date",nil);
    NSString *questionString = NSLocalizedString(@"Question",nil);
    
    // Setup currend date
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc]init];
    [dateFormatter setDateStyle:NSDateFormatterLongStyle];
    [dateFormatter setTimeStyle:NSDateFormatterShortStyle];
    NSDate *date =[NSDate date];
    NSString *formattedDateString = [dateFormatter stringFromDate:date];
    
    // Init mutable string
    NSMutableString *parsedArrayString = [[NSMutableString alloc] initWithString:@"<html><head><style>h4 { color:#1c64a5;}</style></head><body>"];
    
    // Main header
    [parsedArrayString appendString:[NSString stringWithFormat:@"<h4><b>%@</b><br></h4>", title]];
    [parsedArrayString appendString:[NSString stringWithFormat:@"<b>%@:</b> %@<br>", titleString, broadcastTitleString]];
    [parsedArrayString appendString:[NSString stringWithFormat:@"<b>%@:</b> %@<br><br>", dateString, formattedDateString]];
    
    // Parse votings
    for (int i=0; i<[inputArray count]; i++) {
        NSDictionary *currentVote = [inputArray objectAtIndex:i];
        BOOL answerTypeCheck = [[currentVote objectForKey:@"answerType"] boolValue];
        NSString *question = [currentVote objectForKey:@"question"];
        [parsedArrayString appendString:[NSString stringWithFormat:@"%@%@%@%@%@%@",
                                         @"<b>",
                                         questionString,
                                         @": ",
                                         @"</b>",
                                         question,
                                         @"<br>"]];
        NSMutableArray *answerTypeArray = [[NSMutableArray alloc] initWithObjects:
                           NSLocalizedString(@"Answered yes", nil),
                           NSLocalizedString(@"Answered no", nil),
                           nil];
        if (answerTypeCheck) {
            [answerTypeArray addObject:NSLocalizedString(@"Refrained", nil)];
        }
        
        int yesCount = 0;
        int noCount = 0;
        int refrainCount = 0;
        
        NSArray *answers = [currentVote objectForKey:@"answers"];
        
        // Parse answers
        for (int i = 0; i<[answers count]; i++) {
            NSDictionary *currentAnswer = [answers objectAtIndex:i];
            int answerType = [[currentAnswer objectForKey:@"answer"] integerValue];
            if (answerType == 0) {
                yesCount = yesCount+1;
            }
            if (answerType == 1) {
                noCount = noCount+1;
            }
            if (answerType == 2) {
                refrainCount = refrainCount+1;
            }
        }
        
        // Answers counters
        if (!answerTypeCheck) {
        [parsedArrayString appendString:[NSString stringWithFormat:@"%@%@%@%@%i%@%@%@%@%@%i%@",
                                         @"<b>",
                                         [answerTypeArray objectAtIndex:0],
                                         @": ",
                                         @"</b>",
                                         yesCount,
                                         @"<br>",
                                         @"<b>",
                                         [answerTypeArray objectAtIndex:1],
                                         @": ",
                                         @"</b>",
                                         noCount,
                                         @"<br>"]];
        }
        else {
            [parsedArrayString appendString:[NSString stringWithFormat:@"%@%@%@%@%i%@%@%@%@%@%i%@%@%@%@%@%i%@",
                                             @"<b>",
                                             [answerTypeArray objectAtIndex:0],
                                             @": ",
                                             @"</b>",
                                             yesCount,
                                             @"<br>",
                                             @"<b>",
                                             [answerTypeArray objectAtIndex:1],
                                             @": ",
                                             @"</b>",
                                             noCount,
                                             @"<br>",
                                             @"<b>",
                                             [answerTypeArray objectAtIndex:2],
                                             @": ",
                                             @"</b>",
                                             refrainCount,
                                             @"<br>"]];
        }
        
        
        [parsedArrayString appendString:[NSString stringWithFormat:@"%@%@%@%@",
                                         @"<b>",
                                         NSLocalizedString(@"Voting details",nil),
                                         @":",
                                         @"</b><br>"]];
        
        // Parse user names
        for (int i = 0; i<[answers count]; i++) {
            NSDictionary *currentAnswer = [answers objectAtIndex:i];
            NSString *userName = [currentAnswer objectForKey:@"name"];
            int answerType = [[currentAnswer objectForKey:@"answer"] integerValue];
            NSString *answer = @"";
            if (answerType == 0) {
                answer = NSLocalizedString(@"Yes",nil);
            }
            else if (answerType == 1) {
                answer = NSLocalizedString(@"No",nil);
            }
            else if (answerType == 2) {
                answer = NSLocalizedString(@"Refrain",nil);
            }
        
        [parsedArrayString appendString:[NSString stringWithFormat:@"<li>%@%@%@%@</li>",
                                         userName,
                                         @": ",
                                         answer,
                                         @"<br>"]];
        }
        
        [parsedArrayString appendString:@"<br><br>"];
        
        
    }
    // close HTML tags
    [parsedArrayString appendString:@"</body></html>"];
    
    generatedHTMLString =parsedArrayString;
}



@end


























