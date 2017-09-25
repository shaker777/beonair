//
//  Sharing.h
//  Speakermate
//
//  Created by Alexander Troitsky on 28.06.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "LocalizationSystem.h"


#define SHARE_DATA_AUDIO 1
#define SHARE_DATA_VOTING 2
#define SHARE_DATA_FRIEND 3
#define SHARE_DATA_SUPPORT 4

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@interface Sharing : NSObject 
{    
    NSString                    *broadcastTitleString;
    NSString                    *soundFilePath;
    
    NSString                    *generatedHTMLString;
}

@property(nonatomic,retain)     NSString *broadcastTitleString;
@property(nonatomic,retain)     NSString *soundFilePath;

-(NSString*) setMailSubject:(int) sharingType;
-(NSMutableString*) setMailBody:(int) sharingType withAttachmentFileSize:(NSUInteger) fileSize;

-(void) generateHTML: (NSArray *) inputArray;
@end
