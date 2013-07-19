//
//  CellVoteDetails.h
//  Speakermate
//
//  Created by Alexander Troitsky on 09.06.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellVoteDetails : UITableViewCell
{
    IBOutlet UILabel *nameLabel;
    IBOutlet UILabel *headerLabel;
}

- (void) hideName:(BOOL) hide;
- (void)setName:(NSString *)newName;
- (void) hideHeader:(BOOL) hide;
- (void)setHeader:(NSString *)newHeader;

@end
