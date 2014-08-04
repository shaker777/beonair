//
//  CellMessage.h
//  Speakermate
//
//  Created by Alexander Troitsky on 25.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellMessage : UITableViewCell
{
    IBOutlet UITextView *messageText;
    IBOutlet UIButton *starButton;
}

- (void)setMessage:(NSString *)newMessage;
- (void) setTag:(NSInteger)tag;
- (void) setStarButtonImage:(BOOL) status;
@end
