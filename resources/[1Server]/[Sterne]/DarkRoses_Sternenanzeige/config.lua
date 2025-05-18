local seconds, minutes = 1000, 60000
cfg = {}

cfg.Wait = 5 * minutes -- time in msec between two checks.
cfg.es_extended = 'es_extended' -- Your es_extended name

-- which job should be chekced
cfg.jobs = {
    'police',
    'sheriff',
    'fib',
}

-- Command to check what is currently allowed
cfg.Commands = {
    'illegal'
}

cfg.CheckMessages = {
    [0] = {'~y~What is allowed?\n', '~s~ATM rob: ~r~no\n~s~Shop rob: ~r~no\n~s~Bank rob: ~r~no\n~s~Vangelico: ~r~no'},
    [1] = {'~y~What is allowed?\n', '~s~ATM rob: ~g~yes\n~s~Shop rob: ~r~no\n~s~Bank rob: ~r~no\n~s~Vangelico: ~r~no'},
    [2] = {'~y~What is allowed?\n', '~s~ATM rob: ~g~yes\n~s~Shop rob: ~g~yes\n~s~Bank rob: ~r~no\n~s~Vangelico: ~r~no'},
    [3] = {'~y~What is allowed?\n', '~s~ATM rob: ~g~yes\n~s~Shop rob: ~g~yes\n~s~Bank rob: ~g~yes\n~s~Vangelico: ~r~no'},
    [4] = {'~y~What is allowed?\n', '~s~ATM rob: ~g~yes\n~s~Shop rob: ~g~yes\n~s~Bank rob: ~g~yes\n~s~Vangelico: ~r~no'},
    [5] = {'~y~What is allowed?\n', '~s~ATM rob: ~g~yes\n~s~Shop rob: ~g~yes\n~s~Bank rob: ~g~yes\n~s~Vangelico: ~g~yes'},
}

cfg.oneStar = 1 -- How many players with the job have be on the server to display one star?
cfg.twoStars = 2 -- How many players with the job have be on the server to display two stars?
cfg.threeStars = 3 -- How many players with the job have be on the server to display three stars?
cfg.fourStars = 4 -- How many players with the job have be on the server to display four stars?
cfg.fiveStars = 5 -- How many players with the job have be on the server to display five stars?

-- Position:
-- To adjust the position and size of the stars, please go to html/style.css 
-- There you can edit this!