//
//  CellRoot.h
//  Speakermate
//
//  Created by Alexander Troitsky on 22.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellRoot : UITableViewCell 
{
    IBOutlet UILabel *cellLabel;
    IBOutlet UILabel *cellCommentLabel;
   // IBOutlet UIImageView *cellImage;
}

- (void)setIcon:(NSString *)newIcon;
- (void)setSelectedIcon:(NSString *)newIcon;
- (void)setName:(NSString *)newName;
- (void)setComment:(NSString *)newComment;

@property (nonatomic, weak) IBOutlet UIImageView *cellImage;

@end
