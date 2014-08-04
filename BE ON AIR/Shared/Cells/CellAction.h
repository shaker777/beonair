//
//  CellAction.h
//  Speakermate
//
//  Created by Alexander Troitsky on 25.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellAction : UITableViewCell
{
    IBOutlet UILabel *titleLabel;
    IBOutlet UILabel *counterLabel;
    //IBOutlet UIImageView *counterBg;
}

- (void)setTitle:(NSString *)newTitle;
- (void)setCounter:(NSString *)newCounter;
- (void)hideCounter:(BOOL) show;

@end