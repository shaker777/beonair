//
//  ButtonCell.m
//  BeONAIR
//
//  Created by Alexander Troitsky on 12.11.2017.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import "ButtonCell.h"
#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]

@interface ButtonCell ()
@property (nonatomic, strong) UIButton *button;
@end

@implementation ButtonCell

- (instancetype) initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]){
        [self initialize];
    }
    return self;
}


- (void) initialize
{
    self.backgroundColor = [UIColor clearColor];
    
    if (self.button == nil) {
        self.button = [UIButton buttonWithType:UIButtonTypeSystem];
        self.button.titleLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
        [self.button setTintColor:[UIColor whiteColor]];
        self.button.backgroundColor = BLUE_COLOR;
        [self addSubview:self.button];
        
        self.button.layer.cornerRadius = 8;
    }
    [self.button setTitle:self.title forState:UIControlStateNormal];
    
}
- (void) layoutSubviews {
    self.button.frame = CGRectMake(10, 2, self.frame.size.width-20, self.frame.size.height-4);
}

-(void) setTitle:(NSString *)title {
    [self.button setTitle:title forState:UIControlStateNormal];
}


@end
