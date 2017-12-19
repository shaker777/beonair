//
//  CellRoot.m
//  Speakermate
//
//  Created by Alexander Troitsky on 22.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "CellRoot.h"

@implementation CellRoot

- (void)setIcon:(NSString *)newIcon
{
    _cellImage.image = [UIImage imageNamed:(newIcon)];
    //_cellImage.highlightedImage = [UIImage imageNamed:(newIcon)];
}

- (void)setSelectedIcon:(NSString *)newIcon
{
    _cellImage.highlightedImage = [UIImage imageNamed:(newIcon)];
}

- (void)setName:(NSString *)newName
{
    cellLabel.text = newName;
}

- (void)setComment:(NSString *)newComment
{
    cellCommentLabel.text = newComment;
}



@end
