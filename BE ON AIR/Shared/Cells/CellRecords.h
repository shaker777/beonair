//
//  CellRecords.h
//  Speakermate
//
//  Created by Alexander Troitsky on 30.01.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellRecords : UITableViewCell
{
    IBOutlet UITextField *titleTextField;
    IBOutlet UILabel *savedDurationLabel;
    IBOutlet UILabel *savedDateLabel;
    
    IBOutlet UIImageView *editImage;
}


- (void)setTitle:(NSString *)newTitle;
- (void)setSavedDate:(NSString *)newDate;
- (void)setSavedDuration:(NSString *)newDuration;

- (void)hideDurationLabel:(BOOL) show;
- (void)hideEditImage:(BOOL) show;

-(void) setTextFieldState:(BOOL) state;
-(void) setTextFieldTag:(int) tag;

-(void) hideLabels;
@end
